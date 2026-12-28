return {
    -- Show git change (change, delete, add) signs in vim sign column
    {
        "lewis6991/gitsigns.nvim",
        config = function()
            require("config.gitsigns")
        end,
    },
    {
        "NeogitOrg/neogit",
        -- loaded on first :Neogit (git keymaps are in lua/mappings.lua)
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
