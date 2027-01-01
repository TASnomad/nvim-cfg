local utils = require("utils")
local keymap = vim.keymap

keymap.set("n", "k", "kzz")
keymap.set("n", "j", "jzz")
keymap.set("n", "p", "pzz")
keymap.set("n", "P", "Pzz")
keymap.set("n", "G", "Gzz")
keymap.set("n", "x", "xzz")
keymap.set("n", "<PageUp>", "<PageUp>zz")
keymap.set("n", "<PageDown>", "<PageDown>zz")

keymap.set("n", "<C-H>", "<C-W><C-H>", { desc = "Go to left window" })
keymap.set("n", "<C-K>", "<C-W><C-K>", { desc = "Go to upper window" })
keymap.set("n", "<C-L>", "<C-W><C-L>", { desc = "Go to right window" })
keymap.set("n", "<C-J>", "<C-W><C-J>", { desc = "Go to lower window" })

-- Clear search highlights and multicursors (:h mcursor-clear). Stands in for the default
-- CTRL-L, which is taken by window navigation above.
local mc_ns = vim.api.nvim_create_namespace('nvim.multicursor')
keymap.set("n", "<Esc>", function()
    vim.cmd.nohlsearch()
    vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
end, { desc = "Clear search highlights and multicursors" })

-- Continuous visual shifting (does not exit Visual mode), `gv` means
-- to reselect previous visual area, see https://superuser.com/q/310417/736190
keymap.set("x", "<", "<gv")
keymap.set("x", ">", ">gv")

keymap.set("n", "<leader>tt", "<cmd>tabnew<cr>", {
    silent = true,
    desc = "Create a new tab"
})

keymap.set("n", "<leader>tn", "<cmd>tabnext<cr>", {
    silent = true,
    desc = "Go to next tab",
})


keymap.set("n", "<leader>tp", "<cmd>tabprevious<cr>", {
    silent = true,
    desc = "Go to previous tab",
})

keymap.set("n", "<leader>ev", "<cmd>tabnew $MYVIMRC  <bar> tcd %:h<cr>", {
    silent = true,
    desc = "Edit config (init.lua)"
})

-- gx: Neovim's built-in is used (opens the URL / path under cursor, cross-platform)

-- Delete the current buffer; windows showing it are closed too (plain :bdelete).
-- `confirm`: unsaved changes are asked about instead of failing.
keymap.set("n", "<leader>bk", "<cmd>confirm bdelete<cr>", {
    silent = true,
    desc = "Delete buffer",
})

-- lazy.nvim can't re-source the config, so restart Nvim instead: the session
-- (windows, buffers, tabs) is saved and restored, see `:h :restart`.
keymap.set("n", "<leader>sv", "<cmd>restart<cr>", {
    silent = true,
    desc = "Restart nvim (reload config)"
})

-- Insert empty lines below / above: Neovim's built-in ]<Space> / [<Space>, typed
-- )<Space> / (<Space> (AZERTY remap at the end of this file).

-- Reselect the text that has just been pasted, see also https://stackoverflow.com/a/4317090/6064933.
keymap.set("n", "<leader>v", "printf('`[%s`]', getregtype()[0])", {
    expr = true,
    desc = "Reselect last paste",
})

-- Always use very magic mode for searching
keymap.set("n", "/", [[/\v]], {
    desc = "Search (very magic regex)"
})

-- Close location list or quickfix list if they are present, see https://superuser.com/q/355325/736190
keymap.set("n", [[\x]], "<cmd>windo lclose <bar> cclose <cr>", {
    silent = true,
    desc = "Close quickfix and location lists",
})

-- Use Esc to quit builtin terminal
keymap.set("t", "<Esc>", [[<c-\><c-n>]])

--  Keep cursor position after yanking
keymap.set({ "n", "x" }, "y", "myy")

-- Neovide specific mappings
if vim.g.neovide then
    if vim.g.is_mac then
        local keymapOpts = { noremap = true, silent = true }
        -- Using system clipboard
        keymap.set({ "n", "v" }, "<D-c>", '"+y<CR>', keymapOpts)
        keymap.set({ "n", "v" }, "<D-v>", '"+p<CR>', keymapOpts)
        keymap.set({ "t", "!" }, "<D-v>", "<C-R>+", keymapOpts)
        keymap.set({ "n", "v" }, "<D-x>", '"+x', keymapOpts)
    end
end

-- Move current line up and down
keymap.set(
    "n",
    "<A-k>",
    function()
        utils.switch_line(vim.fn.line("."), "up")
    end,
    { desc = "move line up" }
)

keymap.set(
    "n",
    "<A-j>",
    function()
        utils.switch_line(vim.fn.line("."), "down")
    end,
    { desc = "move line down" }
)

-- Move current visual-line selection up and down
keymap.set(
    "x",
    "<A-k>",
    function()
        utils.move_selection("up")
    end,
    { desc = "move selection up" }
)

keymap.set(
    "x",
    "<A-j>",
    function()
        utils.move_selection("down")
    end,
    { desc = "move selection down" }
)

-- Built-in undo tree (Neovim 0.12+): moving the cursor in it restores that state.
-- packadd here, not at startup: lazy.nvim resets the runtimepath when it starts.
keymap.set("n", "<leader>u", function()
    vim.cmd.packadd("nvim.undotree")
    require("undotree").open({ command = "80vnew" })
end, {
    silent = true,
    desc = "Toggle undo tree"
})

-- Pickers (snacks.picker, configured to behave like telescope: lua/config/picker.lua)
keymap.set("n", "<leader>ff", function() require("snacks").picker.files() end, {
    desc = "Search files"
})

keymap.set("n", "<leader>fg", function() require("snacks").picker.grep() end, {
    desc = "Search text (grep)"
})

keymap.set("n", "<leader>fh", function() require("snacks").picker.help() end, {
    desc = "Search help"
})

keymap.set("n", "<leader>ft", function() require("snacks").picker.tags() end, {
    desc = "Search tags"
})

keymap.set("n", "<leader>fb", function() require("snacks").picker.buffers() end, {
    desc = "Search buffers"
})

keymap.set("n", "<leader>fr", function() require("snacks").picker.recent() end, {
    desc = "Search recent files"
})

-- TODO/FIX/HACK/WARN/PERF/NOTE/TEST comments (source registered by todo-comments.nvim)
keymap.set("n", "<leader>fT", function() require("snacks").picker.todo_comments() end, {
    desc = "Search TODO comments"
})

-- Git: everything else happens in Neogit (stage, commit, pull/push, fetch, branches),
-- or in the <C-g> terminal. Hunk navigation/preview: lua/config/gitsigns.lua.
keymap.set("n", "<leader>gg", "<cmd>Neogit<cr>", { desc = "Open Neogit" })
keymap.set({ "n", "x" }, "<leader>gb", "<cmd>Gitsigns blame<cr>", { desc = "Blame file" })

-- AZERTY: [ and ] need AltGr (PC) or Option+Shift (Mac), ( and ) are unshifted.
-- Use ( and ) as the [ / ] prefixes: )d / (d diagnostics, )c / (c git hunks,
-- )q / (q quickfix... (remap = true so they reach the [ / ] mappings).
-- Cost: Vim's sentence motions ( and ).
keymap.set({ "n", "x", "o" }, "(", "[", { remap = true, desc = "[ (AZERTY)" })
keymap.set({ "n", "x", "o" }, ")", "]", { remap = true, desc = "] (AZERTY)" })

-- Floating shell (snacks.nvim terminal): persistent, toggled from normal or terminal mode.
-- In the terminal: double <Esc> for normal mode, q (normal mode) hides it.
local function toggle_terminal()
    require("snacks").terminal.toggle(nil, {
        win = { position = "float", border = "double", width = 0.9, height = 0.9 },
    })
end
keymap.set({ "n", "t" }, "<C-g>", toggle_terminal, { desc = "Toggle terminal" })
