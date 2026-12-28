local lazy_opts = {
    -- no plugin needs luarocks (avoids the hererocks errors in :checkhealth lazy)
    rocks = { enabled = false },
    ui = {
        border = "rounded",
        title = "Plugin manager",
        title_pos = "center",
    },
}

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
    vim.fn.system {
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    }
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    import = "plugins"
}, lazy_opts)
