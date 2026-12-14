#!/usr/bin/env python3
"""Stand-in for `unzip` on build machines that lack it (Vercel).

Handles the forms Flutter uses: unzip [-o] [-q] FILE -d DIR
Keeps Unix file permissions, so extracted tools stay executable.
"""
import os
import sys
import zipfile


def main(argv):
    args = [a for a in argv if a not in ("-o", "-q", "-oq", "-qo")]
    if "-d" in args:
        i = args.index("-d")
        dest = args[i + 1]
        del args[i : i + 2]
    else:
        dest = "."
    if len(args) != 1:
        sys.exit(f"unzip.py: unsupported arguments: {argv}")
    with zipfile.ZipFile(args[0]) as z:
        for info in z.infolist():
            path = z.extract(info, dest)
            mode = (info.external_attr >> 16) & 0o7777
            if mode and not info.is_dir():
                os.chmod(path, mode)


if __name__ == "__main__":
    main(sys.argv[1:])
