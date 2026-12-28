return {
    -- Show git change (change, delete, add) signs in vim sign column
    {
        "lewis6991/gitsigns.nvim",
        config = function()
            require("config.gitsigns")
        end,
    },
    {
        "tpope/vim-fugitive",
        config = function()
            require("config.fugitive")
        end,
    },
    {
        "NeogitOrg/neogit",
        -- loaded on first :Neogit (<leader>gg is mapped in lua/config/fugitive.lua)
        cmd = { "Neogit", "NeogitCommit", "NeogitLogCurrent", "NeogitResetState" },
        dependencies = {
            "nvim-lua/plenary.nvim",  -- required
            "sindrets/diffview.nvim", -- optional - Diff integration
        }
    },
    {
        "sindrets/diffview.nvim",
        cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose", "DiffviewToggleFiles",
            "DiffviewFocusFiles", "DiffviewRefresh", "DiffviewLog" },
    },
}
