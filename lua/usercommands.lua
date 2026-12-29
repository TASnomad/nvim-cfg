local utils = require("utils")

-- Since Nvim 0.12 the LSP commands are `:lsp ...`, and nvim-lspconfig no longer
-- defines :LspInfo & co when `:lsp` exists: recreate them for convenience.
if vim.fn.exists(":lsp") == 2 then
    vim.api.nvim_create_user_command("LspLog", function()
        vim.cmd("tabedit " .. vim.lsp.log.get_filename())
    end, { desc = "Show LSP logs" })

    vim.api.nvim_create_user_command("LspInfo", "checkhealth vim.lsp", { desc = "Show LSP info" })
    vim.api.nvim_create_user_command("LspRestart", "lsp restart", { desc = "Restart LSP server" })
    vim.api.nvim_create_user_command("LspStart", "lsp enable", { desc = "Start LSP server" })
end

vim.api.nvim_create_user_command(
    "Datetime",
    function(opts)
        local args = opts.args ~= "" and tonumber(opts.args) or nil
        vim.print(utils.iso_time(args))
    end,
    {
        nargs = "?"
    }
)

utils.cabbrev("man", "Man")
