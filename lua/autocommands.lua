local utils = require("utils")

-- Do not use smart case in command line mode, extracted from https://vi.stackexchange.com/a/16511/15292.
local dynamic_smartcase_group = vim.api.nvim_create_augroup('dynamic_smartcase', { clear = true })
vim.api.nvim_create_autocmd({ 'CmdlineEnter' }, {
    group = dynamic_smartcase_group,
    pattern = ':',
    command = 'set nosmartcase'
})
vim.api.nvim_create_autocmd({ 'CmdlineLeave' }, {
    group = dynamic_smartcase_group,
    pattern = ':',
    command = 'set smartcase'
})

-- Do not use number and relative number for terminal inside nvim
local term_settings_group = vim.api.nvim_create_augroup('term_settings', { clear = true })
vim.api.nvim_create_autocmd({ 'TermOpen' }, {
    group = term_settings_group,
    pattern = '*',
    command = 'setlocal norelativenumber nonumber'
})
-- Go to insert mode by default to start typing command
vim.api.nvim_create_autocmd({ 'TermOpen' }, {
    group = term_settings_group,
    pattern = '*',
    command = 'startinsert'
})

local numbertoggle_group = vim.api.nvim_create_augroup('numbertoggle', { clear = true })
vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "InsertLeave", "WinEnter" }, {
    group = numbertoggle_group,
    pattern = '*',
    command = 'if &nu | set rnu  | endif'
})
vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost", "InsertEnter", "WinLeave" }, {
    group = numbertoggle_group,
    pattern = '*',
    command = 'if &nu | set nornu | endif'
})


-- Format on save with LSP: at most one BufWritePre per buffer (re-created, not
-- stacked, when clients attach again, e.g. after :LspRestart), only when an
-- attached client can format. Formats with every attached client that can.
local lsp_format_group = vim.api.nvim_create_augroup("lsp_format_on_save", { clear = true })
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("lsp", { clear = true }),
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if not (client and client:supports_method("textDocument/formatting", args.buf)) then
            return
        end
        vim.api.nvim_clear_autocmds({ group = lsp_format_group, buffer = args.buf })
        vim.api.nvim_create_autocmd("BufWritePre", {
            group = lsp_format_group,
            buffer = args.buf,
            callback = function()
                -- the formatting client may have been stopped since
                if #vim.lsp.get_clients({ bufnr = args.buf, method = "textDocument/formatting" }) > 0 then
                    vim.lsp.buf.format({ bufnr = args.buf, async = false })
                end
            end,
        })
    end
})

-- Display a message when the current file is not in utf-8 format.
-- Note that we need to use `unsilent` command here because of this issue:
-- https://github.com/vim/vim/issues/4379
vim.api.nvim_create_autocmd({ "BufRead" }, {
    group = vim.api.nvim_create_augroup("non_utf8_file", { clear = true }),
    pattern = '*',
    callback = function()
        if vim.bo.fileencoding ~= 'utf-8' then
            vim.notify("File not in UTF-8 format!", vim.log.levels.WARN, { title = "File format" })
        end
    end
})


local custom_highlight_group = vim.api.nvim_create_augroup('custom_highlight', { clear = true })
vim.api.nvim_create_autocmd({ "ColorScheme" }, {
    pattern = '*',
    group = custom_highlight_group,
    -- Define or override some highlight groups
    callback = function()
        local highlights = {
            -- For cursor colors
            Cursor                     = { bold = true, bg = "#00C918", fg = "black" },
            Cursor2                    = { fg = "red", bg = "red" },
            -- Multicursors look like the main cursor; their selections use VS Code's blue
            MCursor                    = { bold = true, bg = "#00C918", fg = "black" },
            MCursorVisual              = { bg = "#264F78" },
            -- For floating window border
            FloatBorder                = { fg = "LightGreen", bg = "NONE" },
            -- For matching parentheses
            MatchParen                 = { bold = true, underline = true },
            -- Diagnostic virtual text with line backgrounds (the Error Lens look)
            DiagnosticVirtualTextError = { fg = "#E04343", bg = "#3B1F1F" },
            DiagnosticVirtualTextWarn  = { fg = "#CCA82A", bg = "#2F2A1A" },
            DiagnosticVirtualTextInfo  = { fg = "#3794FF", bg = "#1A2535" },
            DiagnosticVirtualTextHint  = { fg = "#1EB464", bg = "#1A2B22" },
        }

        for group, opts in pairs(highlights) do
            vim.api.nvim_set_hl(0, group, opts)
        end

        -- mini.tabline: current buffer's tab in green, underlined, on a brighter background
        -- (unsaved changes keep the colourscheme's yellow); "Tab 2/3" section in purple
        for _, group in ipairs({ "MiniTablineCurrent", "MiniTablineModifiedCurrent" }) do
            local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
            hl.underline = true
            hl.bg = "#3d59a1"
            vim.api.nvim_set_hl(0, group, hl)
        end
        vim.api.nvim_set_hl(0, "MiniTablineCurrent",
            vim.tbl_extend("force", vim.api.nvim_get_hl(0, { name = "MiniTablineCurrent" }), { fg = "#9ece6a" }))
        vim.api.nvim_set_hl(0, "MiniTablineTabpagesection", { fg = "#1f2335", bg = "#bb9af7", bold = true })
    end
})

-- highlight yanked region, see `:h lua-highlight`
vim.api.nvim_create_autocmd({ "TextYankPost" }, {
    pattern = "*",
    group = vim.api.nvim_create_augroup("highlight_yank", { clear = true }),
    callback = function()
        vim.hl.hl_op { higroup = "IncSearch", timeout = 300 }
    end
})

-- Auto-create directory when saving a file, in case some intermediate directory does not exist
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
    pattern = "*",
    group = vim.api.nvim_create_augroup("auto_create_dir", { clear = true }),
    callback = function(ctx)
        local dir = vim.fn.fnamemodify(ctx.file, ":p:h")
        utils.may_create_dir(dir)
    end
})

-- Automatically reload the file if it is changed outside of Nvim, see https://unix.stackexchange.com/a/383044/221410.
-- It seems that `checktime` does not work in command line. We need to check if we are in command
-- line before executing this command, see also https://vi.stackexchange.com/a/20397/15292 .
local auto_read_group = vim.api.nvim_create_augroup('auto_read', { clear = true })

vim.api.nvim_create_autocmd({ "FileChangedShellPost" }, {
    pattern = '*',
    group = auto_read_group,
    callback = function()
        vim.notify("File changed on disk. Buffer reloaded!", vim.log.levels.WARN, { title = "File watcher" })
    end
})
vim.api.nvim_create_autocmd({ "FocusGained", "CursorHold" }, {
    pattern = '*',
    group = auto_read_group,
    callback = function()
        if vim.fn.getcmdwintype() == '' then
            vim.cmd("checktime")
        end
    end
})

-- Large files: tag them with the `bigfile` filetype. LSP configs, treesitter and
-- ftplugins all key off the filetype, so nothing attaches to that buffer, and
-- nothing global (like eventignore) is touched: other buffers are not affected.
local big_file_size = 10 * 1024 * 1024 -- 10MB

vim.filetype.add({
    pattern = {
        [".*"] = {
            function(path, buf)
                if path and buf and vim.fn.getfsize(path) > big_file_size then
                    return "bigfile"
                end
            end,
            { priority = math.huge }, -- checked before any other filetype rule
        },
    },
})

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("big_file", { clear = true }),
    pattern = "bigfile",
    callback = function(args)
        vim.bo[args.buf].swapfile = false
        vim.bo[args.buf].undolevels = -1
        vim.wo[0][0].foldmethod = "manual" -- like :setlocal, skips the Lua foldexpr
        vim.b[args.buf].completion = false -- blink.cmp checks this
        vim.notify("Big file: LSP, treesitter and folding disabled", vim.log.levels.WARN,
            { title = "Big file" })
    end,
})

local resume_cursor_position_group = vim.api.nvim_create_augroup('resume_cursor_position', { clear = true })
vim.api.nvim_create_autocmd({ "BufReadPost" }, {
    pattern = '*',
    group = resume_cursor_position_group,
    -- Resume the last cursor position, except for commit messages, when a go-to-line
    -- command is given (`+23`, or `+` for the last line), or when the saved line is invalid.
    callback = function(args)
        if vim.bo[args.buf].filetype:match("commit") then
            return
        end

        for _, arg in ipairs(vim.v.argv) do
            if arg:match("^%+%d*$") then
                return
            end
        end

        local last_line = vim.api.nvim_buf_get_mark(args.buf, '"')[1]
        if last_line > 1 and last_line <= vim.api.nvim_buf_line_count(args.buf) then
            vim.cmd("normal! g`\"zvzz")
        end
    end
})
