-- nvim-notify is only the display backend: noice.nvim owns `vim.notify` and
-- routes every notification here (so they also show up in `:Noice` history).
-- Do not assign `vim.notify = require("notify")` here: whichever plugin loads
-- last would win, and noice would be bypassed.
--
-- Alternative: replace nvim-notify with snacks.nvim's notifier, noice prefers
-- it as backend when enabled (one plugin fewer, different look):
--   1. remove the "rcarriga/nvim-notify" spec (lua/plugins/ui.lua) and this file
--   2. in the snacks opts, add: notifier = { enabled = true, timeout = 1500 }
local nvim_notify = require('notify')

nvim_notify.setup {
  -- Animation style
  stages = "fade_in_slide_out",
  -- Default timeout for notifications
  timeout = 1500,
  background_color = "#2E3440",
}
