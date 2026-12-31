-- mason itself is set up by its plugin spec (lua/plugins/lsp.lua)
local mason_dap = require("mason-nvim-dap")
local dap       = require("dap")
local dapui     = require("dapui")

mason_dap.setup({
    ensure_installed = { "codelldb" },
    automatic_installation = true,
    handlers = {
        function(config)
            mason_dap.default_setup(config)
        end,
    },
})

dapui.setup()

dap.adapters.codelldb = {
    type = "server",
    port = "${port}",
    executable = {
        command = "codelldb",
        args = { "--port", "${port}" },
    }
}


dap.configurations.cpp = {
    {
        name = "Launch file",
        type = "codelldb",
        request = "launch",
        program = function()
            return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
        end,
        cwd = "${workspaceFolder}",
        stopAtEntry = false,
        MIMode = "lldb"
    },
    {
        name = "Attach to lldbserver :1234",
        type = "codelldb",
        request = "launch",
        program = function()
            return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
        end,
        cwd = "${workspaceFolder}",
        MIMode = "lldb",
        miDebuggerServerAdddress = "localhost:1234",
        miDebuggerPath = "/usr/bin/lldb"
    }
}
dap.configurations.asm = dap.configurations.cpp
dap.configurations.c = dap.configurations.cpp
dap.configurations.rust = dap.configurations.cpp

-- Debugger keymaps (global: available in every buffer once nvim-dap is loaded)
vim.keymap.set("n", "<leader>du", dapui.toggle, { desc = "Toggle debugger UI" })
vim.keymap.set("n", "<leader>dt", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
vim.keymap.set("n", "<leader>dc", dap.continue, { desc = "Continue" })
vim.keymap.set("n", "<leader>dsi", dap.step_into, { desc = "Step Into" })
vim.keymap.set("n", "<leader>dso", dap.step_over, { desc = "Step Over" })
vim.keymap.set("n", "<leader>dst", dap.step_out, { desc = "Step Out" })
vim.keymap.set("n", "<leader>dr", dap.repl.open, { desc = "Open REPL" })
vim.keymap.set("n", "<leader>dl", dap.run_last, { desc = "Run Last" })
vim.keymap.set("n", "<leader>dq", function()
    dap.terminate()
    dapui.close()
end, { desc = "Terminate" })
vim.keymap.set("n", "<leader>db", dap.list_breakpoints, { desc = "List Breakpoints" })
vim.keymap.set("n", "<leader>de", function()
    dap.set_exception_breakpoints({ "all" })
end, { desc = "Set Exception Breakpoints" })
