function screenshot-pin
    set geometry $(slurp)
    if test $status -ne 0
        return 1
    end

    set geometry_match (string match -r '^(\d+),(\d+)\s+(\d+)x(\d+)$' -- $geometry)
    set feh_geometry "$geometry_match[4]x$geometry_match[5]+$geometry_match[2]+$geometry_match[3]"
    grim -g "$geometry" - | feh - --class feh-pinned-screenshot -g "$feh_geometry" --scale-down --auto-zoom --no-menus
end
