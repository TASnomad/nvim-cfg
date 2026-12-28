local utils = require("utils")

function _G.inspect(item)
    vim.print(item)
end

vim.g.is_win = (utils.has("win32") or utils.has("win64")) and true or false
vim.g.is_linux = (utils.has("unix") and (not utils.has("macunix"))) and true or false
vim.g.is_mac = utils.has("macunix") and true or false

vim.g.logging_level = "info"

-- Disable perl provider
vim.g.loaded_perl_provider = 0
-- Disable ruby provider
vim.g.loaded_ruby_provider = 0
-- Disable node provider
vim.g.loaded_node_provider = 0
-- do not load menu
vim.g.did_install_default_menus = 1


-- No plugin needs the Python provider (vim-mundo was the last one)
vim.g.loaded_python3_provider = 0

vim.g.mapleader = " "

vim.g.vimsyn_embed = 'l'

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

if vim.g.is_win then
    vim.g.netrw_http_cmd = 'curl --ssl-no-revoke -Lo'
end


vim.g.loaded_2html_plugin = 1

-- Do not load zipPlugin.vim, gzip.vim and tarPlugin.vim (all these plugins are
-- related to checking files inside compressed files)
vim.g.loaded_zipPlugin = 1
vim.g.loaded_gzip = 1
vim.g.loaded_tarPlugin = 1

-- Do not load the tutor plugin
vim.g.loaded_tutor_mode_plugin = 1

-- Builtin matchparen (highlight the matching bracket, style: MatchParen in
-- lua/autocommands.lua) and matchit (`%` on if/else/end, HTML tags...) are kept on.

-- Disable sql omni completion, it is broken.
vim.g.loaded_sql_completion = 1

