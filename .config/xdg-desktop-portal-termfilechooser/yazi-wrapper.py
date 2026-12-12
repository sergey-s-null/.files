#!/usr/bin/env python3
import argparse
import logging
import os
import subprocess
import sys
from argparse import ArgumentParser, Namespace
from pathlib import Path


def enable_logging():
    logging.basicConfig(
        filename=Path(__file__).parent / f"{Path(__file__).name}.log",
        level=logging.DEBUG,
    )


if "DEBUG_WRAPPER" in os.environ:
    enable_logging()


LOGGER = logging.getLogger(__name__)


class LoggingArgumentParser(argparse.ArgumentParser):
    def __init__(self, *args, **kwargs) -> None:
        self.__logger = logging.getLogger(__name__)
        super().__init__(*args, **kwargs)

    def error(self, message: str) -> None:
        self.__logger.error(f"Argument parser error: {message}")
        self.exit(2)


def main() -> int:
    args = parse_args()

    if args.debug == 1:
        enable_logging()

    yazi_args = ["yazi", f"--chooser-file={args.out}", args.path]
    full_cmd = [*args.termcmd, *yazi_args]
    LOGGER.info(f"Running {full_cmd!r}")

    env = os.environ.copy()
    env["YAZI_CONFIG_HOME"] = Path("~/.config/yazi-root/file-picker").expanduser()
    if args.save == 1:
        env["FILE_PICKER_SAVE"] = str(1)
        env["FILE_PICKER_CHOOSER_FILE"] = args.out
        env["FILE_PICKER_SAVE_FILE_NAME"] = Path(args.path).name
    else:
        env["FILE_PICKER_DIRECTORY"] = str(args.directory)
        env["FILE_PICKER_MULTIPLE"] = str(args.multiple)

    result = subprocess.run(full_cmd, check=False, env=env)

    return result.returncode


def parse_args() -> Namespace:
    parser = build_args_parser()
    args = parser.parse_args()
    validate_args(args)
    return args


def build_args_parser() -> ArgumentParser:
    parser = LoggingArgumentParser(
        description="Wrapper script invoked by xdg-desktop-portal-termfilechooser."
    )

    parser.add_argument(
        "multiple",
        choices=[0, 1],
        type=int,
        help="Whether selecting multiple files is allowed",
    )
    parser.add_argument(
        "directory",
        choices=[0, 1],
        type=int,
        help="Whether selecting a directory is requested",
    )
    parser.add_argument(
        "save",
        choices=[0, 1],
        type=int,
        help="Whether saving a file is requested",
    )
    parser.add_argument(
        "path",
        help="Initial path passed to the file chooser",
    )
    parser.add_argument(
        "out",
        help="Output file path for selected results",
    )
    parser.add_argument(
        "debug",
        choices=[0, 1],
        type=int,
        help="Debug flag ('1' to enable debug output)",
    )
    parser.add_argument(
        "termcmd",
        nargs=argparse.REMAINDER,
        help="Remaining positional arguments forming TERMCMD",
    )

    return parser


def validate_args(args: Namespace):
    assert args.termcmd is not None, "TERMCMD is None"
    p = Path(args.path)
    if args.save == 1:
        assert p.parent.exists(), (
            f"Parent directory for save path does not exist: {args.path}"
        )
    else:
        assert p.exists(), f"Path does not exist: {args.path}"


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as e:
        LOGGER.error(e)
        raise
