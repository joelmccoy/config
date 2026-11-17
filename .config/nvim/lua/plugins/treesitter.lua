return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = function()
    local success = require("nvim-treesitter").update(nil, { summary = true }):wait(300000)
    if not success then
      error("Tree-sitter parser update failed; see :TSLog")
    end
  end,
  config = function()
    require("config.treesitter")
  end,
}
