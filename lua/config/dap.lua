-- mason itself is set up by its plugin spec (lua/plugins/lsp.lua)
local mason_dap = require("mason-nvim-dap")
local dap       = require("dap")
local dapui     = require("dapui")

-- The default handler (mason_dap.default_setup) registers the codelldb adapter and its
-- "LLDB: Launch" / "LLDB: Launch (args)" configurations for c, cpp, rust, swift and zig.
mason_dap.setup({
    ensure_installed = { "codelldb" },
    automatic_installation = true,
    handlers = {},
})

dapui.setup()

-- asm reuses the c configurations: same table, so if codelldb is still being installed,
-- the entries mason-nvim-dap appends to c once it finishes show up for asm too.
dap.configurations.c = dap.configurations.c or {}
dap.configurations.asm = dap.configurations.c

-- VS Code look: codicon signs (Nerd Font) with fixed VS Code colours, independent of the
-- colorscheme. Re-applied on :colorscheme, which clears custom highlight groups.
local function set_highlights()
    vim.api.nvim_set_hl(0, "DapBreakpoint", { fg = "#E51400" })
    vim.api.nvim_set_hl(0, "DapBreakpointRejected", { fg = "#848484" })
    vim.api.nvim_set_hl(0, "DapStopped", { fg = "#FFCC00" })
    vim.api.nvim_set_hl(0, "DapStoppedLine", { bg = "#4B4B18" })
end
set_highlights()
vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("dap_highlights", { clear = true }),
    callback = set_highlights,
})

vim.fn.sign_define("DapBreakpoint", { text = "\u{EA71}", texthl = "DapBreakpoint" })                      -- cod-circle_filled
vim.fn.sign_define("DapBreakpointCondition", { text = "\u{EAA7}", texthl = "DapBreakpoint" })             -- cod-debug_breakpoint_conditional
vim.fn.sign_define("DapLogPoint", { text = "\u{EAAB}", texthl = "DapBreakpoint" })                        -- cod-debug_breakpoint_log
vim.fn.sign_define("DapBreakpointRejected", { text = "\u{EABC}", texthl = "DapBreakpointRejected" })      -- cod-circle
vim.fn.sign_define("DapStopped", { text = "\u{EB8B}", texthl = "DapStopped", linehl = "DapStoppedLine" }) -- cod-debug_stackframe

-- Open the UI when a session starts, close it when it ends.
dap.listeners.after.event_initialized.dapui_config = function() dapui.open() end
dap.listeners.before.event_terminated.dapui_config = function() dapui.close() end
dap.listeners.before.event_exited.dapui_config = function() dapui.close() end

-- Left click in the gutter (sign / number column) of a file buffer whose filetype has a
-- debug configuration toggles a breakpoint on that line; any other click keeps its default
-- behaviour. Special buffers (file tree, dap-ui panels, help, terminals) are left alone.
vim.keymap.set("n", "<LeftMouse>", function()
    local pos = vim.fn.getmousepos()
    if pos.winid ~= 0 and pos.line > 0 then
        local info = vim.fn.getwininfo(pos.winid)[1]
        local bo = vim.bo[info.bufnr]
        if pos.wincol <= info.textoff and bo.buftype == ""
            and not vim.tbl_isempty(dap.configurations[bo.filetype] or {}) then
            vim.api.nvim_set_current_win(pos.winid)
            vim.api.nvim_win_set_cursor(pos.winid, { pos.line, 0 })
            dap.toggle_breakpoint()
            return
        end
    end
    vim.api.nvim_feedkeys(vim.keycode("<LeftMouse>"), "n", false)
end, { desc = "Toggle breakpoint on gutter click" })

-- Debugger keymaps (global: available in every buffer once nvim-dap is loaded)
local function terminate()
    dap.terminate()
    dapui.close() -- in case the adapter never reports the end, or the UI was opened by hand
end

-- Session
vim.keymap.set("n", "<leader>dc", dap.continue, { desc = "Continue / start" })
vim.keymap.set("n", "<leader>dl", dap.run_last, { desc = "Run last" })
vim.keymap.set("n", "<leader>dr", dap.restart, { desc = "Restart" })
vim.keymap.set("n", "<leader>dq", terminate, { desc = "Terminate" })
vim.keymap.set("n", "<leader>dp", dap.pause, { desc = "Pause" })
-- Stepping
vim.keymap.set("n", "<leader>di", dap.step_into, { desc = "Step into" })
vim.keymap.set("n", "<leader>do", dap.step_over, { desc = "Step over" })
vim.keymap.set("n", "<leader>dO", dap.step_out, { desc = "Step out" })
vim.keymap.set("n", "<leader>dC", dap.run_to_cursor, { desc = "Run to cursor" })
-- Breakpoints
vim.keymap.set("n", "<leader>dt", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
vim.keymap.set("n", "<leader>dT", function()
    vim.ui.input({ prompt = "Breakpoint condition: " }, function(condition)
        if condition and condition ~= "" then dap.set_breakpoint(condition) end
    end)
end, { desc = "Conditional breakpoint" })
vim.keymap.set("n", "<leader>dL", function()
    vim.ui.input({ prompt = "Log message: " }, function(message)
        if message and message ~= "" then dap.set_breakpoint(nil, nil, message) end
    end)
end, { desc = "Logpoint" })
vim.keymap.set("n", "<leader>db", dap.list_breakpoints, { desc = "List breakpoints" })
vim.keymap.set("n", "<leader>dB", dap.clear_breakpoints, { desc = "Clear all breakpoints" })
-- No filters given: pick from the ones the debug adapter offers
vim.keymap.set("n", "<leader>de", function() dap.set_exception_breakpoints() end,
    { desc = "Exception breakpoints" })
-- Inspection / UI
vim.keymap.set({ "n", "x" }, "<leader>dh", function() dapui.eval() end, { desc = "Evaluate under cursor / selection" })
vim.keymap.set("n", "<leader>dd", dapui.toggle, { desc = "Toggle debugger UI" })

-- VS Code function keys (disabled for now). Shifted F-keys reach Neovim as <S-Fn> or,
-- in some terminals, as F(n+12), so both forms are mapped.
-- vim.keymap.set("n", "<F5>", dap.continue, { desc = "Debug: continue / start" })
-- vim.keymap.set("n", "<S-F5>", terminate, { desc = "Debug: terminate" })
-- vim.keymap.set("n", "<F17>", terminate, { desc = "Debug: terminate" })
-- vim.keymap.set("n", "<F9>", dap.toggle_breakpoint, { desc = "Debug: toggle breakpoint" })
-- vim.keymap.set("n", "<F10>", dap.step_over, { desc = "Debug: step over" })
-- vim.keymap.set("n", "<F11>", dap.step_into, { desc = "Debug: step into" })
-- vim.keymap.set("n", "<S-F11>", dap.step_out, { desc = "Debug: step out" })
-- vim.keymap.set("n", "<F23>", dap.step_out, { desc = "Debug: step out" })
