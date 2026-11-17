local treesitter = require("nvim-treesitter")
local available = {}
local pending = {}

for _, language in ipairs(treesitter.get_available()) do
  available[language] = true
end

local function start_highlighting(buffer, language)
  if not vim.api.nvim_buf_is_loaded(buffer)
    or vim.bo[buffer].buftype ~= ""
    or vim.treesitter.language.get_lang(vim.bo[buffer].filetype) ~= language
  then
    return
  end

  local success, err = pcall(vim.treesitter.start, buffer, language)
  if not success then
    vim.notify("Tree-sitter highlighting failed: " .. tostring(err), vim.log.levels.WARN)
  end
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("TreesitterHighlighting", { clear = true }),
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "" then
      return
    end

    local language = vim.treesitter.language.get_lang(event.match)
    if not language or not available[language] then
      return
    end

    if vim.tbl_contains(treesitter.get_installed("parsers"), language) then
      start_highlighting(event.buf, language)
      return
    end

    if pending[language] then
      pending[language][event.buf] = true
      return
    end

    pending[language] = { [event.buf] = true }
    treesitter.install({ language }):await(vim.schedule_wrap(function(err, success)
      local buffers = pending[language]
      pending[language] = nil

      if err or not success then
        vim.notify("Tree-sitter installation failed for " .. language .. "; see :TSLog", vim.log.levels.WARN)
        return
      end

      for buffer in pairs(buffers) do
        start_highlighting(buffer, language)
      end
    end))
  end,
})
