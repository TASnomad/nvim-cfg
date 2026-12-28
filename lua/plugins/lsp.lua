return {
    "folke/neoconf.nvim",
    -- the only mason.setup(): lua/config/lsp.lua and lua/config/dap.lua rely on it
    { "williamboman/mason.nvim", opts = {} },
    "williamboman/mason-lspconfig.nvim",
    -- lua_ls setup for Neovim config / plugins: runtime + required plugins only
    {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {
            -- Only for Neovim Lua (lazydev's default is every Lua project): this config,
            -- installed plugins, or a repo that looks like a Neovim plugin.
            enabled = function(root_dir)
                local function real(p) return vim.uv.fs_realpath(p) or vim.fs.normalize(p) end
                local root = real(root_dir)
                for _, dir in ipairs({ vim.fn.stdpath("config"), vim.fn.stdpath("data") }) do
                    dir = real(dir)
                    if root == dir or vim.startswith(root, dir .. "/") then return true end
                end
                return vim.uv.fs_stat(root .. "/plugin") ~= nil or vim.uv.fs_stat(root .. "/.lazy.lua") ~= nil
            end,
            library = {
                -- luv types, only when `vim.uv` is used in the file
                { path = "${3rd}/luv/library", words = { "vim%.uv" } },
            },
        },
    },
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "folke/neoconf.nvim",
        },
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            require("config.lsp")
        end,
    },
}
