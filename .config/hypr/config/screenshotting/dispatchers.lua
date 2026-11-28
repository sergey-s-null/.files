local screenshotsDirectory = "$HOME/Pictures/scr/$(date +%Y)/$(date +%m)/"
local fileNameFormat = "%d_%H-%M-%S_%3N.png"

return {
    simple = hl.dsp.exec_cmd(
        "geometry=$(slurp)"
        .. " && scrdir=" .. screenshotsDirectory
        .. " && mkdir -p $scrdir"
        .. " && grim -g \"$geometry\" - | tee $scrdir/$(date +" .. fileNameFormat .. ") | wl-copy"
    ),
    modify_before_save = hl.dsp.exec_cmd("fish -c screenshot-modify"),
    pin = hl.dsp.exec_cmd("fish -c screenshot-pin"),
}
