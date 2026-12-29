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
    -- Listed buffers as tabs, ordered by buffer number (underline on the current one:
    -- `custom_highlight` group in lua/autocommands.lua)
    {
        "nvim-mini/mini.tabline",
        lazy = false,
        dependencies = "nvim-tree/nvim-web-devicons",
        opts = {
            -- "<bufnr> <icon> <name> [●] │" (● = unsaved changes): labels are plain text in
            -- the tab's colours, so the separator is a character, not a coloured slant
            format = function(buf_id, label)
                local modified = vim.bo[buf_id].modified and "● " or ""
                return " " .. buf_id .. MiniTabline.default_format(buf_id, label) .. modified .. "│"
            end,
            -- "Tab 2/3" section (only with several tabpages) at the right edge
            tabpage_section = "right",
        },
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
            require("config.indent-blankline")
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
        -- Colour hex literals with their own colour as background
        "nvim-mini/mini.hipatterns",
        event = { "BufReadPost", "BufNewFile" },
        config = function()
            local hipatterns = require("mini.hipatterns")
            -- #RRGGBBAA and 0xRRGGBB: coloured with the RGB part (alpha ignored)
            local function hex_group(prefix_len)
                return function(_, match)
                    return hipatterns.compute_hex_color_group("#" .. match:sub(prefix_len + 1, prefix_len + 6), "bg")
                end
            end
            hipatterns.setup({
                highlighters = {
                    hex_color = hipatterns.gen_highlighter.hex_color(),
                    hex_color_alpha = { pattern = "#%x%x%x%x%x%x%x%x%f[%W]", group = hex_group(1) },
                    hex_color_0x = { pattern = "%f[%w]0[xX]%x%x%x%x%x%x%f[%W]", group = hex_group(2) },
                },
            })
        end,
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
        cmd = "ZenMode",
        opts = {}
    },
}
