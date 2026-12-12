#!/usr/bin/env python3
import subprocess
import sys
from pathlib import Path


def main() -> int:
    if len(sys.argv) < 7:
        print(
            "Usage: termfilechooser.py <multiple> <directory> <save> <path> <out> <debug> [TERMCMD...]",
            file=sys.stderr,
        )
        return 2

    _multiple, directory, save, path, out, debug, *termcmd = sys.argv[1:]

    if not termcmd:
        print("Error: missing TERMCMD arguments", file=sys.stderr)
        return 2

    if debug == "1":
        print(
            f"DEBUG: multiple={_multiple!r} directory={directory!r} save={save!r} "
            f"path={path!r} out={out!r} termcmd={termcmd!r}",
            file=sys.stderr,
        )

    cmd = "yazi"
    cwd_file = f"{out}.1"

    if save == "1":
        # save a file
        yazi_args = [cmd, f"--chooser-file={out}", path]
    elif directory == "1":
        # upload files from a directory
        yazi_args = [cmd, f"--chooser-file={out}", f"--cwd-file={cwd_file}", path]
    elif _multiple == "1":
        # upload multiple files
        yazi_args = [cmd, f"--chooser-file={out}", path]
    else:
        # upload only 1 file
        yazi_args = [cmd, f"--chooser-file={out}", path]

    full_cmd = [*termcmd, *yazi_args]
    if debug == "1":
        print(f"DEBUG: running {full_cmd!r}", file=sys.stderr)

    result = subprocess.run(full_cmd, check=False)

    if directory == "1":
        Path(cwd_file).unlink(missing_ok=True)

    return result.returncode


if __name__ == "__main__":
    sys.exit(main())
