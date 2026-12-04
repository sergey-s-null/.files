-- Input configuration
-- https://wiki.hypr.land/Configuring/Basics/Variables/#input

local keys = require("config.keys")

-- Command to list available options: "localectl list-x11-keymap-options"
hl.config({
    input = {
        kb_layout = "us,ru",
        kb_variant = ",",
        -- kb_options = "grp:win_space_toggle",
        kb_options = "fkeys:basic_13-24",
        accel_profile = "flat",
    },
    -- Uncomment the section below to enable software cursors; this can help with cursor display or behavior issues
    -- cursor = {
    --     no_hardware_cursors = 1,
    -- },
})

hl.bind("SUPER + " .. keys.SPACE, hl.dsp.exec_cmd("hyprctl switchxkblayout main next"))

hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "down", action = "close" })
hl.gesture({ fingers = 3, direction = "up", action = "fullscreen" })
hl.gesture({ fingers = 3, direction = "left", action = "float" })
