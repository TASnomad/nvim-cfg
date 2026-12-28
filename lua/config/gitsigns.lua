local gs = require("gitsigns")

gs.setup {
    signs = {
        add = { text = "+" },
        change = { text = "~" },
        delete = { text = "_" },
        topdelete = { text = "‾" },
        changedelete = { text = "│" },
    },
    -- Off by default: in-buffer word diff draws changed words in reverse video,
    -- which looks like colour glitches while editing. Toggle it with <leader>hw.
    word_diff = false,
    on_attach = function(bufnr)
        local function map(mode, l, r, opts)
            opts = opts or {}
            opts.buffer = bufnr
            vim.keymap.set(mode, l, r, opts)
        end

        -- Navigation
        map("n", "]c", function()
            if vim.wo.diff then
                return "]c"
            end
            vim.schedule(function()
                gs.nav_hunk('next')
            end)
            return "<Ignore>"
        end, { expr = true, desc = "next hunk" })

        map("n", "[c", function()
            if vim.wo.diff then
                return "[c"
            end
            vim.schedule(function()
                gs.nav_hunk('prev')
            end)
            return "<Ignore>"
        end, { expr = true, desc = "previous hunk" })

        -- Actions
        map("n", "<leader>hp", gs.preview_hunk, { desc = "Preview git hunk" })
        map("n", "<leader>hb", function()
            gs.blame_line { full = true }
        end, { desc = "Blame current line" })
        map("n", "<leader>hw", gs.toggle_word_diff, { desc = "Toggle git word diff" })
    end,
}
