function screenshot
    set geometry $(slurp)
    if test $status -ne 0
        return 1
    end

    set scrdir $(xdg-user-dir PICTURES)/scr/$(date +%Y)/$(date +%m)
    set filepath $scrdir/$(date +%d_%H-%M-%S_%3N.png)
    mkdir -p $scrdir
    grim -g "$geometry" - | tee $filepath | wl-copy
end