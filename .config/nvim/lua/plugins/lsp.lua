return {
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = { "b0o/schemastore.nvim" },
  config = function()
    vim.lsp.config("lua_ls", {
      settings = {
        Lua = {
          runtime = { version = "LuaJIT" },
          diagnostics = { globals = { "vim" } },
          workspace = {
            checkThirdParty = false,
            library = { vim.env.VIMRUNTIME },
          },
          telemetry = { enable = false },
        },
      },
    })
    local yaml_schemas = require("schemastore").yaml.schemas()
    yaml_schemas.kubernetes = { "**/k8s/**", "**/kubernetes/**" }
    vim.lsp.config("yamlls", {
      settings = {
        yaml = {
          schemaStore = { enable = false, url = "" },
          schemas = yaml_schemas,
        },
      },
    })
    vim.lsp.config("jsonls", {
      settings = {
        json = {
          schemas = require("schemastore").json.schemas(),
          validate = { enable = true },
        },
      },
    })
    vim.lsp.config("ruff", {
      on_attach = function(client)
        client.server_capabilities.hoverProvider = false
      end,
    })
    vim.lsp.enable({
      "lua_ls",
      "gopls",
      "tsc",
      "yamlls",
      "jsonls",
      "bashls",
      "ty",
      "ruff",
      "tofu_ls",
      "helm_ls",
      "dockerls",
      "taplo",
      "marksman",
    })
  end,
}
