return {
  "saghen/blink.cmp",
  version = "1.*",
  lazy = false,
  opts = {
    keymap = { preset = "enter" },
    completion = {
      documentation = { auto_show = true },
    },
  },
  config = function(_, opts)
    local blink = require("blink.cmp")
    blink.setup(opts)
    vim.lsp.config("*", { capabilities = blink.get_lsp_capabilities() })
  end,
}
