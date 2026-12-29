-- VS Code-like statusline: one flat global bar, colours from the colorscheme.
--   NORMAL  [branch] main +3 ~1 -2  [error] 2 [warn] 1          Ln 42, Col 7   Spaces: 4   UTF-8   LF   lua   lua_ls

local function cursor()
    return "Ln %l, Col %v"
end

local function indent()
    if vim.bo.expandtab then
        return "Spaces: " .. vim.fn.shiftwidth()
    end
    return "Tab Size: " .. vim.bo.tabstop
end

local eol = { unix = "LF", dos = "CRLF", mac = "CR" }

local function lsp_clients()
    local names = {}
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
        table.insert(names, client.name)
    end
    return table.concat(names, ", ")
end

-- Line counts from gitsigns (already computed for the sign column).
local function diff_source()
    local s = vim.b.gitsigns_status_dict
    if s then
        return { added = s.added, modified = s.changed, removed = s.removed }
    end
end

-- The colorscheme's lualine theme, with the text in the theme's main foreground
-- (Normal) instead of its dimmer statusline grey. Called again on :colorscheme.
local function theme()
    local t = require("lualine.utils.loader").load_theme("auto")
    local fg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).fg
    if fg then
        t.normal.c.fg = string.format("#%06x", fg)
    end
    return t
end

require("lualine").setup({
    options = {
        theme = theme,
        globalstatus = true,
        component_separators = "",
        section_separators = "",
        -- keep showing the file window while the cursor is in the tree
        ignore_focus = { "NvimTree" },
    },
    sections = {
        lualine_a = { "mode" },
        lualine_b = {},
        lualine_c = {
            { "branch", icon = "\u{f47f}" },
            { "diff",   source = diff_source, padding = { left = 0, right = 1 } },
            {
                "diagnostics",
                sections = { "error", "warn" },
                symbols = { error = "\u{f057} ", warn = "\u{f071} " },
                always_visible = true,
                update_in_insert = false,
            },
        },
        lualine_x = {
            cursor,
            indent,
            { "encoding",   fmt = string.upper },
            { "fileformat", fmt = function(ff) return eol[ff] or ff end, icons_enabled = false },
            { "filetype",   colored = true },
            lsp_clients,
        },
        lualine_y = {},
        lualine_z = {},
    },
})
