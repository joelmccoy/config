return {
  {
    dir = vim.fn.expand("~/.local/share/cyberdream.nvim"),
    name = "cyberdream.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("cyberdream").setup({ transparent = true })
      vim.cmd.colorscheme("cyberdream")
    end,
  },
}
