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

    local mason_dap = require "mason-nvim-dap"
    mason_dap.setup {
      ensure_installed = { "coreclr", "codelldb", "js-debug-adapter", "python" },
      automatic_installation = true,
      handlers = {
        python = function(config)
          config.adapters.command = "debugpy-adapter"
          config.configurations[1].pythonPath = function()
            local workspace = vim.fn.getcwd()
            local active_env = vim.env.VIRTUAL_ENV or vim.env.CONDA_PREFIX
            local environments = { workspace .. "/.venv", workspace .. "/venv" }
            if active_env then
              table.insert(environments, 1, active_env)
            end

            local python = vim.fn.has "win32" == 1 and "/Scripts/python.exe" or "/bin/python"
            for _, env in ipairs(environments) do
              local interpreter = env .. python
              if vim.fn.executable(interpreter) == 1 then
                return interpreter
              end
            end
            return vim.fn.executable "python3" == 1 and "python3" or "python"
          end
          mason_dap.default_setup(config)
        end,
      },
    }

    dap.adapters.codelldb = {
      type = "server",
      port = "${port}",
      executable = {
        command = vim.fn.stdpath "data" .. "/mason/bin/codelldb",
        args = { "--port", "${port}" },
      },
    }

    local codelldb_config = {
      {
        name = "Launch file",
        type = "codelldb",
        request = "launch",
        program = function()
          return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
        end,
        cwd = "${workspaceFolder}",
        stopOnEntry = false,
      },
      {
        name = "Attach to process",
        type = "codelldb",
        request = "attach",
        pid = require("dap.utils").pick_process,
        cwd = "${workspaceFolder}",
      },
    }

    dap.configurations.c = codelldb_config
    dap.configurations.cpp = codelldb_config

    dap.adapters["pwa-node"] = {
      type = "server",
      host = "127.0.0.1",
      port = "${port}",
      executable = {
        command = "js-debug-adapter",
        args = { "${port}" },
      },
    }

    dap.adapters["pwa-chrome"] = {
      type = "server",
      host = "127.0.0.1",
      port = "${port}",
      executable = {
        command = "js-debug-adapter",
        args = { "${port}" },
      },
    }

    local js_skip_files = { "<node_internals>/**", "**/node_modules/**" }
    local js_debug_config = {
      {
        name = "Launch file (tsx)",
        type = "pwa-node",
        request = "launch",
        runtimeExecutable = "tsx",
        args = { "${file}" },
        cwd = "${workspaceFolder}",
        sourceMaps = true,
        skipFiles = js_skip_files,
      },
      {
        name = "Launch file (node/compiled JS)",
        type = "pwa-node",
        request = "launch",
        program = "${file}",
        cwd = "${workspaceFolder}",
        sourceMaps = true,
        skipFiles = js_skip_files,
      },
      {
        name = "Launch Chrome (browser)",
        type = "pwa-chrome",
        request = "launch",
        url = function()
          return vim.fn.input("URL: ", "http://localhost:5173")
        end,
        webRoot = "${workspaceFolder}",
        runtimeExecutable = vim.fn.exepath "google-chrome",
        sourceMaps = true,
        skipFiles = js_skip_files,
      },
      {
        name = "Attach Chrome (port 9222)",
        type = "pwa-chrome",
        request = "attach",
        port = 9222,
        webRoot = "${workspaceFolder}",
        sourceMaps = true,
        skipFiles = js_skip_files,
      },
      {
        name = "Attach to node (port 9229)",
        type = "pwa-node",
        request = "attach",
        port = 9229,
        cwd = "${workspaceFolder}",
        sourceMaps = true,
        skipFiles = js_skip_files,
      },
    }

    for _, language in ipairs { "typescript", "typescriptreact", "javascript", "javascriptreact" } do
      dap.configurations[language] = js_debug_config
    end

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
    end, { desc = "DAP continue" })

    vim.keymap.set("n", "<Leader>db", function()
      dap.toggle_breakpoint()
    end, { desc = "DAP toggle breakpoint" })
  end,
}
