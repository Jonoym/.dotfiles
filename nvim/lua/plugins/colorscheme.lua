return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("catppuccin")
      -- Clear code block fg so injected language highlights show through
      vim.api.nvim_set_hl(0, "@markup.raw.block.markdown", {})
    end,
  },
}
