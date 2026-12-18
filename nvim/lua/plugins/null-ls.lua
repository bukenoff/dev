return {
  "nvimtools/none-ls.nvim",
  dependencies = {
    "nvimtools/none-ls-extras.nvim",
  },
  config = function()
    local null_ls = require "null-ls"

    local code_actions = null_ls.builtins.code_actions

    null_ls.setup {
      sources = {
        code_actions.eslint_d,
      },
    }
  end,
}
