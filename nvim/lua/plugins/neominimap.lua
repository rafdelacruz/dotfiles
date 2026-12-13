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
      },
      float = {
        minimap_width = 10,      -- Default is 20
        max_minimap_height = 25, -- Optional: limits height (default is nil)
      },
    }
  end,
}
