return {
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        config = function()
            require("config.which-key")
        end,
    },
    {
        "kevinhwang91/nvim-bqf",
        ft = "qf",
        config = function()
            require("config.bqf")
        end,
    },
    {
        "nvim-treesitter/nvim-treesitter",
        lazy = false,
        build = ":TSUpdate",
        branch = "main",
        config = function()
            require("config.treesitter")
        end,
    },
    { "nvim-tree/nvim-web-devicons", event = "VeryLazy" },
    -- Highlight URLs inside vim
    { "itchyny/vim-highlighturl",    event = "VeryLazy" },
    {
        "akinsho/bufferline.nvim",
        event = { "BufEnter" },
        config = function()
            require("config.bufferline")
        end,
        dependencies = 'nvim-tree/nvim-web-devicons'
    },
    -- better UI for some nvim actions
    {
        "folke/snacks.nvim",
        -- recommended by snacks (`:checkhealth snacks`)
        priority = 1000,
        opts = {
            input = {},
            -- replaces telescope, with the same behaviour: see lua/config/picker.lua
            picker = require("config.picker"),
        },
    },
    { "akinsho/git-conflict.nvim", version = "*", config = true },
    {
        "nvim-tree/nvim-tree.lua",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            require("config.nvim-tree")
        end,
    },
    {
        "nvim-lualine/lualine.nvim",
        config = function()
            require("config.statusline")
        end
    },
    {
        "lukas-reineke/indent-blankline.nvim",
        config = function()
            require("config.ident-blankline")
        end
    },
    {
        "rcarriga/nvim-notify",
        event = "VeryLazy",
        config = function()
            require("config.nvim-notify")
        end,
    },
    {
        "folke/tokyonight.nvim",
        -- load the colorscheme before every other plugin sets its highlights
        priority = 1000,
        config = function()
            vim.cmd("colorscheme tokyonight-storm")
        end
    },
    {
        "sontungexpt/witch-colors",
        lazy = false,
        opts = {
            style = "bg"
        }
    },
    {
        "folke/noice.nvim",
        event = "VeryLazy",
        dependencies = {
            "MunifTanjim/nui.nvim",
        },
        opts = {
            cmdline = {
                enabled = true,
                view = "cmdline",

                format = {
                    cmdline = {
                        pattern = "^:",
                        icon = "",
                        lang = "vim",
                    },

                    search_down = {
                        kind = "search",
                        pattern = "^/",
                        icon = " ",
                        lang = "regex",
                    },

                    search_up = {
                        kind = "search",
                        pattern = "^%?",
                        icon = " ",
                        lang = "regex",
                    },
                },
            },
            popupmenu = {
                enabled = true,
                -- blink.cmp draws its own menus; this only styles Neovim's native
                -- completion menu (<C-n>, omnifunc). "cmp" would need nvim-cmp.
                backend = "nui"
            },
            presets = {
                bottom_search = true,         -- use a classic bottom cmdline for search
                long_message_to_split = true, -- long messages will be sent to a split
                inc_rename = false,           -- enables an input dialog for inc-rename.nvim
                lsp_doc_border = false,       -- add a border to hover docs and signature help
            },
        },
    },
    {
        "folke/zen-mode.nvim",
        opts = {}
    },
    {
        "numToStr/FTerm.nvim",
        keys = {
            {
                "<C-g>",
                function() require("FTerm").toggle() end,
                desc = "Toggle terminal"
            },
            {
                "<C-g>",
                "<C-\\><C-n><cmd>lua require('FTerm').toggle()<cr>",
                mode = "t",
                desc = "Toggle terminal"
            },
        },
        config = function()
            require("config.fterm")
        end
    },
}
