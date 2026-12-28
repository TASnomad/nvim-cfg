return {
    {
        "mfussenegger/nvim-dap",
        event = "VeryLazy",
        dependencies = {
            "jay-babu/mason-nvim-dap.nvim",
            "rcarriga/nvim-dap-ui",
            "nvim-neotest/nvim-nio",
        },
        config = function()
            require("config.dap")
        end
    },
    -- TODO: highlight
    {
        "folke/todo-comments.nvim",
        opts = {},
        dependencies = { "nvim-lua/plenary.nvim" },
    },
    -- Automatic insertion and deletion of a pair of characters: (), [], {}, "", '', ``
    -- (unlike delimitMate, it doesn't read 'matchpairs', so `a < b` gets no `>`)
    { "nvim-mini/mini.pairs", event = "InsertEnter", opts = {} },
    {
        "wakatime/vim-wakatime",
        lazy = false,
        enabled = function()
            local isPresent = os.getenv("ENABLED_WAKATIME")
            return isPresent ~= nil
        end
    }
}
