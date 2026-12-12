#!/usr/bin/fish

function link_dir --description 'Create a dir symlink with safety checks'
    set -l target $argv[1]
    set -l link $argv[2]

    if test -L $link
        if test (readlink -f $link) = (realpath $target 2>/dev/null; or echo $target)
            echo "OK: Symlink already exists and points to expected target: $link -> $target"
            return 0
        else
            echo "Warning: Symlink already exists but points elsewhere: $link -> "(readlink $link)". Expected target is $target."
            return 1
        end
    else if test -e $link
        echo "Warning: $link already exists and is not a symlink"
        return 1
    end

    mkdir -p (dirname $link)
    ln -s (realpath $target) $link
    echo "OK: Created symlink $link -> $target"
end

link_dir "/home/sergey/.config/yazi-root/regular" "/home/sergey/.config/yazi"
link_dir "/home/sergey/.config/yazi-root/template/plugins/clipboard-reveal.yazi" "/home/sergey/.config/yazi-root/regular/plugins/clipboard-reveal.yazi"
link_dir "/home/sergey/.config/yazi-root/template/plugins/clipboard-reveal.yazi" "/home/sergey/.config/yazi-root/file-picker/plugins/clipboard-reveal.yazi"
link_dir "/home/sergey/.config/yazi-root/template/plugins/file-picker-ext.yazi" "/home/sergey/.config/yazi-root/file-picker/plugins/file-picker-ext.yazi"
