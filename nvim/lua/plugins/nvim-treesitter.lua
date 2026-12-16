return {
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup {
        install_dir = vim.fn.stdpath "data" .. "/site",
      }
      require("nvim-treesitter").install {
        "bash",
        "c",
        "c_sharp",
        "cpp",
        "css",
        "dockerfile",
        "gitignore",
        "go",
        "gomod",
        "gowork",
        "gosum",
        "graphql",
        "html",
        "java",
        "javascript",
        "json",
        "kotlin",
        "lua",
        "markdown",
        "markdown_inline",
        "php",
        "php_only",
        "phpdoc",
        "prisma",
        "rust",
        "svelte",
        "tsx",
        "typescript",
        "vim",
        "vue",
        "yaml",
      }
      local ft = vim.api.nvim_create_augroup("treesitter", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        group = ft,
        callback = function()
          pcall(vim.treesitter.start)
          if vim.bo.filetype ~= "php" then
            vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
}
