-- Toggle floating; freshly floated windows get a sensible size and are centered.
local util = require("./lib/util.lua")

local M = {}

local timer

-- Size/center once the layout has settled (neighbours reflow, fullscreen exits),
-- then make sure the window still has focus.
local function place(win)
    if not win or not win.floating then return end
    hl.dispatch(hl.dsp.focus({ window = win }))

    local w, h = 1300, 800
    if util.has_tag(win, "terminal") then w, h = 800, 600 end

    hl.dispatch(hl.dsp.window.resize({ x = w, y = h }))
    hl.dispatch(hl.dsp.window.center())
    hl.dispatch(hl.dsp.focus({ window = win }))
end

function M.toggle()
    local win = hl.get_active_window()
    if not win then return end

    -- Fullscreen/maximized windows ignore float toggles: leave fullscreen first.
    if win.fullscreen and win.fullscreen ~= 0 then
        hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen", action = "unset" }))
        hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset" }))
    end

    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))

    -- Active window can be nil right after the toggle: keep our own handle.
    place(win)
    -- Second pass after the layout reflow, otherwise center is off by the neighbour's offset.
    timer = hl.timer(function()
        place(win)
    end, { timeout = 80, type = "oneshot" })
end

return M
