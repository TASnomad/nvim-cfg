-- snacks.picker options, tuned to behave like telescope's defaults did
-- (same lists, same in-picker keys, same layout). See TODO.md, "Two pickers".
-- snacks' own extras are kept: <M-h> toggle hidden, <M-i> toggle ignored,
-- <C-g> toggle live grep, <C-b> preview up, <C-s> split, ...
--
-- Known differences that can't be configured away:
--   * no <C-l> (telescope: complete tag)
--   * fuzzy ranking: close matches may be ordered differently

local both = { "i", "n" }

-- Telescope's H / M / L: move to the top / middle / bottom of the *visible* rows,
-- without scrolling. `list.top` is the best visible match; with a reversed layout
-- (the telescope preset) it is drawn on the bottom row.
local function visible_row(where)
    return function(picker)
        local list = picker.list
        local top = list.top
        local rows = math.min(list:height(), list:count() - top + 1)
        if rows < 1 then
            return
        end
        local last = rows - 1
        local offsets = list.reverse
            and { top = last, middle = math.floor(last / 2), bottom = 0 }
            or { top = 0, middle = math.floor(last / 2), bottom = last }
        -- 'scrolloff' would keep the cursor away from the edges (and scroll):
        -- disable it for this move only, and pin the view where it is.
        local scrolloff = list.state.scrolloff
        list.state.scrolloff = 0
        list:view(top + offsets[where], top)
        list.state.scrolloff = scrolloff
    end
end

-- Keys telescope had in the prompt (insert and normal mode)
local telescope_keys = {
    ["<c-x>"] = { "edit_split", mode = both },
    ["<c-u>"] = { "preview_scroll_up", mode = both },
    ["<c-d>"] = { "preview_scroll_down", mode = both },
    ["<c-f>"] = { "preview_scroll_left", mode = both },
    ["<c-k>"] = { "preview_scroll_right", mode = both },
    ["<c-q>"] = { "qflist_all", mode = both }, -- all items to quickfix
    ["<m-q>"] = { "qflist", mode = both },     -- selected items (or all) to quickfix
    ["<PageUp>"] = { "list_scroll_up", mode = both },
    ["<PageDown>"] = { "list_scroll_down", mode = both },
    ["<c-/>"] = { "toggle_help_input", mode = "i" },
    ["<c-_>"] = { "toggle_help_input", mode = "i" }, -- what some terminals send for <C-/>
    ["H"] = { "visible_top", mode = "n" },
    ["M"] = { "visible_middle", mode = "n" },
    ["L"] = { "visible_bottom", mode = "n" },
}

-- Same keys for the results window, when it has focus (normal mode only)
local list_keys = {}
for lhs, spec in pairs(telescope_keys) do
    if spec.mode ~= "i" then
        list_keys[lhs] = spec[1]
    end
end

return {
    ui_select = true,

    -- Telescope's look: prompt at the bottom, best match right above it. Like
    -- telescope, hide the preview when the editor is narrower than 120 columns.
    layout = {
        preset = function()
            return vim.o.columns >= 120 and "telescope" or "telescope_no_preview"
        end,
    },
    layouts = {
        telescope_no_preview = { preset = "telescope", hidden = { "preview" } },
    },

    actions = {
        visible_top = visible_row("top"),
        visible_middle = visible_row("middle"),
        visible_bottom = visible_row("bottom"),
    },

    win = {
        input = { keys = telescope_keys },
        list = { keys = list_keys },
    },

    sources = {
        -- telescope used `rg --files`; snacks would prefer fd (which also lists symlinks)
        files = { cmd = "rg" },
        buffers = {
            sort_lastused = false, -- telescope sorted by buffer number
            win = {
                input = {
                    keys = {
                        ["<c-x>"] = { "edit_split", mode = both }, -- snacks: delete buffer
                        ["<m-d>"] = { "bufdelete", mode = both },  -- telescope's delete buffer
                    },
                },
            },
        },
        -- telescope's oldfiles also listed files under nvim's data/cache/state dirs
        recent = { filter = { paths = false } },
    },
}
