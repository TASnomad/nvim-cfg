require("which-key").setup {
    plugins = {
        marks = true,        -- shows a list of your marks on ' and `
        registers = true,    -- shows your registers on " in NORMAL or <C-r> in INSERT mode
        spelling = {
            enabled = true,  -- enabling this will show WhichKey when pressing z= to select spelling suggestions
            suggestions = 9, -- how many suggestions should be shown in the list?
        },
        -- the presets plugin, adds help for a bunch of default keybindings in Neovim
        -- No actual key bindings are created
        presets = {
            -- operators = true, -- adds help for operators like d, y, ... and registers them for motion / text object completion
            -- motions = true, -- adds help for motions
            -- text_objects = true, -- help for text objects triggered after entering an operator
            -- windows = true, -- default bindings on <c-w>
            nav = true, -- misc bindings to work with windows
            z = true,   -- bindings for folds, spelling and others prefixed with z
            g = true,   -- bindings for prefixed with g
        },
    },
    icons = {
        breadcrumb = "»", -- symbol used in the command line area that shows your active key combo
        separator = "➜", -- symbol used between a key and it's label
        group = "+", -- symbol prepended to a group
    },
    layout = {
        width = { min = 20, max = 50 }, -- min and max width of the columns
        spacing = 1,                    -- spacing between columns
    },
    show_help = true, -- show help message on the command line when the popup is visible
}

-- Readable descriptions for Neovim's built-in LSP keys (:h lsp-defaults).
require("which-key").add({
    { "gr",  group = "LSP" },
    { "grr", desc = "References" },
    { "gri", desc = "Go to implementation" },
    { "grn", desc = "Rename symbol" },
    { "gra", desc = "Code actions", mode = { "n", "x" } },
    { "grt", desc = "Go to type definition" },
    { "grx", desc = "Run code lens" },
    { "gO",  desc = "Document symbols" },
    { "K",   desc = "Hover documentation" },
})

-- Leader group labels (descriptions inside a group carry no "AI:"/"Git:" prefix)
require("which-key").add({
    { "<leader>a", group = "AI" },
    { "<leader>b", group = "Buffer" },
    { "<leader>d", group = "Debug" }, -- lua/config/dap.lua
    { "<leader>e", group = "Config" },
    { "<leader>f", group = "Find" },
    { "<leader>g", group = "Git" },
    { "<leader>h", group = "Git hunk" }, -- lua/config/gitsigns.lua
    { "<leader>o", group = "Open" },
    { "<leader>s", group = "Session" },
    { "<leader>t", group = "Tabs" },
})
