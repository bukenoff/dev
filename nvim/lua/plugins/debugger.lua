return {
  "mfussenegger/nvim-dap",
  dependencies = {
    "rcarriga/nvim-dap-ui",
    "leoluz/nvim-dap-go",
    "nvim-neotest/nvim-nio",
    "jay-babu/mason-nvim-dap.nvim",
    "williamboman/mason.nvim",
  },
  config = function()
    local dap = require "dap"
    local dapui = require "dapui"

    require("dap-go").setup()
    require("dapui").setup()

    require("mason-nvim-dap").setup {
      ensure_installed = { "coreclr" },
      automatic_installation = true,
      handlers = {},
    }

    -- 1. Configure the PHP Adapter
    dap.adapters.php = {
      type = "executable",
      command = "node",
      args = { os.getenv "HOME" .. "/vscode-php-debug/out/phpDebug.js" },
    }

    -- 2. Configure PHP debugging behavior
    dap.configurations.php = {
      {
        type = "php",
        request = "launch",
        name = "Listen for Xdebug",
        port = 9003, -- Must match your xdebug.ini port
        -- If debugging on a remote server/Docker container, map paths:
        -- pathMappings = {
        --   ["/var/web/html"] = "${workspaceFolder}"
        -- }
      },
    }

    dap.listeners.before.attach.dapui_config = function()
      dapui.open()
    end
    dap.listeners.before.launch.dapui_config = function()
      dapui.open()
    end
    dap.listeners.before.event_terminated.dapui_config = function()
      dapui.close()
    end
    dap.listeners.before.event_exited.dapui_config = function()
      dapui.close()
    end

    vim.keymap.set("n", "<Leader>dc", function()
      dap.continue()
    end)
    vim.keymap.set("n", "<Leader>db", function()
      dap.toggle_breakpoint()
    end)
  end,
}
