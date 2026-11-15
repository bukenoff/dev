local jdtls = require "jdtls"
local cmp_nvim_lsp = require "cmp_nvim_lsp"

local capabilities = cmp_nvim_lsp.default_capabilities()

local function on_attach(_, bufnr)
  local opts = { noremap = true, silent = true, buffer = bufnr }
  local function getOptions(description)
    return { noremap = true, silent = true, buffer = bufnr, desc = description }
  end

  local keymap = vim.keymap
  keymap.set("n", "gR", "<cmd>Telescope lsp_references<CR>", opts)
  keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
  keymap.set("n", "gd", "<cmd>Telescope lsp_definitions<CR>", opts)
  keymap.set("n", "gi", "<cmd>Telescope lsp_implementations<CR>", opts)
  keymap.set("n", "gt", "<cmd>Telescope lsp_type_definitions<CR>", opts)
  keymap.set("n", "<leader>cda", vim.lsp.buf.code_action, getOptions "Code actions")
  keymap.set({ "n", "v" }, "<leader>cda", vim.lsp.buf.code_action, getOptions "Code actions")
  keymap.set("n", "<leader>D", "<cmd>Telescope diagnostics bufnr=0<CR>", opts)
  keymap.set("n", "<leader>d", vim.diagnostic.open_float, opts)
  keymap.set("n", "[d", function()
    vim.diagnostic.jump { count = -1, float = true }
  end, opts)
  keymap.set("n", "]d", function()
    vim.diagnostic.jump { count = 1, float = true }
  end, opts)
end

local root_dir = vim.fs.root(0, {
  "gradlew",
  "mvnw",
  ".git",
  "pom.xml",
  "build.gradle",
  "build.gradle.kts",
  "settings.gradle",
  "settings.gradle.kts",
})

local project_name = root_dir and vim.fs.basename(root_dir) or vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
local workspace_dir = vim.fn.stdpath "data" .. "/jdtls-workspace/" .. project_name

jdtls.start_or_attach {
  cmd = { "jdtls", "-data", workspace_dir },
  root_dir = root_dir or vim.fn.getcwd(),
  capabilities = capabilities,
  on_attach = on_attach,
}
