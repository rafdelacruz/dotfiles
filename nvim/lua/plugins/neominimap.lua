return {
  "Isrothy/neominimap.nvim",
  version = "v3.x.x",
  lazy = false,
  init = function()
    vim.g.neominimap = {
      auto_enable = true,
      click = {
          enabled = true,
          auto_switch_focus = true,
        }
    }
  end,
}
