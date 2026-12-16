return {
  "williamboman/mason.nvim",
  dependencies = {
    "williamboman/mason-lspconfig.nvim",
    "jay-babu/mason-null-ls.nvim",
  },
  config = function()
    local mason = require "mason"
    local mason_lspconfig = require "mason-lspconfig"
    local mason_null_ls = require "mason-null-ls"

    mason.setup()

    mason_lspconfig.setup {
      ensure_installed = {
        "ts_ls",
        "html",
        "phpactor",
        "cssls",
        "tailwindcss",
        "vue_ls",
        "kotlin_lsp",
        "lua_ls",
        "emmet_ls",
        "gopls",
        "pyright",
        "rust_analyzer",
        "clangd",
        "biome",
        "jdtls",
        "roslyn_ls",
        "prismals",
      },
      automatic_installation = true,
      automatic_enable = false,
    }

    mason_null_ls.setup {
      ensure_installed = {
        "prettier",
        "stylua",
        "eslint_d",
        "rust_analyzer",
        "clang-format",
        "csharpier",
      },
      automatic_installation = true,
    }
  end,
}
