local fterm = require("FTerm")

---@diagnostic disable: missing-fields
fterm.setup({
    border = "double",
    dimensions = {
        height = 0.9,
        width = 0.9,
    },
})
---@diagnostic enable: missing-fields

-- <C-g> keymaps: in the plugin spec (lua/plugins/ui.lua), they load FTerm on first use
