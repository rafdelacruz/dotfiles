local M = {}

local namespace = vim.api.nvim_create_namespace("clangd-inactive-regions")
local keep_color = 0.55
local inactive_by_buffer = {}

local function color_number(color)
  if type(color) == "number" then
    return color
  end
  if type(color) == "string" then
    return tonumber(color:gsub("^#", ""), 16)
  end
end

local function hex_color(color)
  return string.format("#%06x", color)
end

local function mix_color(foreground, background)
  foreground = color_number(foreground)
  background = color_number(background)
  if not foreground or not background then
    return foreground
  end

  local result = 0
  for shift = 0, 16, 8 do
    local fg = math.floor(foreground / (2 ^ shift)) % 256
    local bg = math.floor(background / (2 ^ shift)) % 256
    local channel = math.floor(keep_color * fg + (1 - keep_color) * bg + 0.5)
    result = result + channel * (2 ^ shift)
  end
  return result
end

local function get_highlight(capture, lang)
  local parts = vim.split(capture, ".", { plain = true })
  for count = #parts, 1, -1 do
    local name = "@" .. table.concat(parts, ".", 1, count)
    for _, candidate in ipairs({ name .. "." .. lang, name }) do
      local ok, highlight = pcall(vim.api.nvim_get_hl, 0, {
        name = candidate,
        link = false,
      })
      if ok and next(highlight) ~= nil then
        return candidate, highlight
      end
    end
  end

  -- Some colorschemes style the Vim highlight group but leave Tree-sitter's
  -- @type capture unlinked.
  if parts[1] == "type" then
    local ok, highlight = pcall(vim.api.nvim_get_hl, 0, { name = "Type", link = false })
    if ok and next(highlight) ~= nil then
      return "Type", highlight
    end
  end

  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  return "Normal", normal
end

local function dimmed_group(capture, lang, background)
  local _, source = get_highlight(capture, lang)
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local foreground = source.fg or normal.fg or 0xdcdcdc
  local dimmed_fg = mix_color(foreground, background)

  local attrs = { fg = hex_color(dimmed_fg) }
  for _, key in ipairs({ "bold", "italic", "underline", "undercurl", "strikethrough", "standout", "sp" }) do
    if source[key] ~= nil then
      attrs[key] = source[key]
    end
  end

  if source.bg then
    attrs.bg = hex_color(mix_color(source.bg, background))
  end
  if source.sp then
    attrs.sp = hex_color(mix_color(source.sp, background))
  end

  local short_capture = capture:gsub("[^%w_]", "_")
  local group = string.format("ClangdInactive_%s_%06x", short_capture, dimmed_fg)
  vim.api.nvim_set_hl(0, group, attrs)
  return group
end

local function byte_column(bufnr, row, character, encoding)
  local line = vim.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1] or ""
  return vim.str_byteindex(line, encoding, character)
end

local function before(row_a, col_a, row_b, col_b)
  return row_a < row_b or (row_a == row_b and col_a < col_b)
end

local function intersect(start_row, start_col, end_row, end_col, region)
  local first = region.start
  local last = region.finish

  if before(start_row, start_col, first[1], first[2]) then
    start_row, start_col = first[1], first[2]
  end
  if before(last[1], last[2], end_row, end_col) then
    end_row, end_col = last[1], last[2]
  end

  if before(start_row, start_col, end_row, end_col) then
    return start_row, start_col, end_row, end_col
  end
end

local function capture_priority(capture, start_row, start_col, end_row, end_col)
  local _, dots = capture:gsub("%.", "")
  local span = math.max(1, (end_row - start_row) * 10000 + end_col - start_col)
  local specificity = math.max(0, 40 - math.floor(math.log(span + 1) / math.log(2)))
  return 300 + math.min(dots, 20) * 4 + specificity
end

local function add_mark(bufnr, row, col, end_row, end_col, group, priority)
  if not before(row, col, end_row, end_col) then
    return
  end

  vim.api.nvim_buf_set_extmark(bufnr, namespace, row, col, {
    end_row = end_row,
    end_col = end_col,
    hl_group = group,
    priority = priority,
  })
end

local function render(bufnr, state)
  if not vim.api.nvim_buf_is_loaded(bufnr) then
    return
  end

  vim.api.nvim_buf_clear_namespace(bufnr, namespace, 0, -1)

  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local background = normal.bg
    or (vim.o.background == "dark" and 0x181818 or 0xffffff)
  local normal_fg = normal.fg or 0xc0c0c0
  local base_group = "ClangdInactiveBase"
  vim.api.nvim_set_hl(0, base_group, { fg = hex_color(mix_color(normal_fg, background)) })

  local regions = {}
  for _, region in ipairs(state.regions) do
    local start_row = region.start.line
    local start_col = byte_column(bufnr, start_row, region.start.character, state.encoding)
    local finish_row = region["end"].line
    local finish_col = byte_column(bufnr, finish_row, region["end"].character, state.encoding)

    local converted = {
      start = { start_row, start_col },
      finish = { finish_row, finish_col },
    }
    regions[#regions + 1] = converted
    add_mark(bufnr, start_row, start_col, finish_row, finish_col, base_group, 200)
  end

  local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
  if not ok or not parser then
    return
  end

  local filetype = vim.bo[bufnr].filetype
  local lang = vim.treesitter.language.get_lang(filetype) or filetype
  local query = vim.treesitter.query.get(lang, "highlights")
  if not query then
    return
  end

  local trees = parser:parse()
  for _, tree in ipairs(trees or {}) do
    local root = tree:root()
    for _, region in ipairs(regions) do
      for capture_id, node in query:iter_captures(
        root,
        bufnr,
        region.start[1],
        region.finish[1]
      ) do
        local capture = query.captures[capture_id]
        local start_row, start_col, end_row, end_col = node:range()
        local row, col, last_row, last_col = intersect(
          start_row,
          start_col,
          end_row,
          end_col,
          region
        )

        if row then
          local group = dimmed_group(capture, lang, background)
          add_mark(
            bufnr,
            row,
            col,
            last_row,
            last_col,
            group,
            capture_priority(capture, start_row, start_col, end_row, end_col)
          )
        end
      end
    end
  end
end

function M.setup()
  vim.lsp.handlers["textDocument/inactiveRegions"] = function(err, params, ctx)
    if err or not params or not params.textDocument or not params.textDocument.uri then
      return
    end

    local bufnr = vim.uri_to_bufnr(params.textDocument.uri)
    if not vim.api.nvim_buf_is_loaded(bufnr) then
      return
    end

    local client = ctx and vim.lsp.get_client_by_id(ctx.client_id)
    local encoding = client and client.offset_encoding or "utf-16"
    local state = { regions = params.regions or {}, encoding = encoding }
    inactive_by_buffer[bufnr] = state
    render(bufnr, state)
  end

  local group = vim.api.nvim_create_augroup("ClangdInactiveRegions", { clear = true })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function()
      for bufnr, state in pairs(inactive_by_buffer) do
        render(bufnr, state)
      end
    end,
  })
  vim.api.nvim_create_autocmd("BufWipeout", {
    group = group,
    callback = function(event)
      inactive_by_buffer[event.buf] = nil
    end,
  })
end

return M

