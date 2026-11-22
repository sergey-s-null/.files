-- TODO: Try make that inside of fish script when both monitors will be available.

-- local leftOffset = 20
-- local rightOffset = 20
-- local topOffset = 50
-- local bottomOffset = 20

-- local left = "max("
--     .. leftOffset .. ", "
--     .. "min(monitor_w - window_w - " .. rightOffset .. ", window_x))"
-- local top = "max("
--     .. topOffset .. ", "
--     .. "min(monitor_h - window_h - " .. bottomOffset .. ", window_y))"

hl.window_rule({
    match = {
        class = "feh-pinned-screenshot",
    },
    opaque = true,
    no_anim = true,
    float = true,
    pin = true,
    keep_aspect_ratio = true,
    rounding = 0,
    -- move = {
    --     left,
    --     top
    -- },
})
