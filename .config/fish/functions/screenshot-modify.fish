function screenshot-modify
    set geometry $(slurp)
    if test $status -ne 0
        return 1
    end

    set scrdir $(xdg-user-dir PICTURES)/scr/$(date +%Y)/$(date +%m)
    set filepath $scrdir/$(date +%d_%H-%M-%S_%3N.png)
    mkdir -p $scrdir
    grim -g "$geometry" - | satty --filename - --output-filename $filepath
    [ -f $filepath ] && wl-copy <"$filepath"
end
