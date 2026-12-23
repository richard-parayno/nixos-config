"""Add upscaled sizes to every Xcursor file in a directory, in place.

The upstream theme only ships 32px images, so any larger size (including 32px
on a fractionally scaled display) falls back to 32 physical pixels.

usage: add-sizes.py <cursors dir> <size>...
"""

import struct
import sys
from pathlib import Path

from PIL import Image

IMAGE = 0xFFFD0002


def read_frames(data):
    ntoc = struct.unpack_from("<I", data, 12)[0]
    for i in range(ntoc):
        kind, _, pos = struct.unpack_from("<3I", data, 16 + 12 * i)
        if kind != IMAGE:
            continue
        nominal, _, w, h, xhot, yhot, delay = struct.unpack_from("<7I", data, pos + 8)
        yield nominal, w, h, xhot, yhot, delay, data[pos + 36 : pos + 36 + 4 * w * h]


def scale_frame(frame, size):
    nominal, w, h, xhot, yhot, delay, pixels = frame
    nw, nh = (round(v * size / nominal) for v in (w, h))
    # Pixel art: oversample with nearest, then average down, which keeps edges
    # sharp at fractional ratios. Pixels are premultiplied, so each channel is
    # resized on its own rather than letting Pillow premultiply again.
    bands = [
        band.resize((w * 8, h * 8), Image.Resampling.NEAREST).resize(
            (nw, nh), Image.Resampling.BOX
        )
        for band in Image.frombytes("RGBA", (w, h), pixels).split()
    ]
    return (
        size,
        nw,
        nh,
        xhot * size // nominal,
        yhot * size // nominal,
        delay,
        Image.merge("RGBA", bands).tobytes(),
    )


def write_cursor(frames):
    pos = 16 + 12 * len(frames)
    toc, body = b"", b""
    for nominal, w, h, xhot, yhot, delay, pixels in frames:
        toc += struct.pack("<3I", IMAGE, nominal, pos + len(body))
        body += struct.pack("<9I", 36, IMAGE, nominal, 1, w, h, xhot, yhot, delay)
        body += pixels
    return struct.pack("<4s3I", b"Xcur", 16, 0x10000, len(frames)) + toc + body


def main():
    sizes = [int(s) for s in sys.argv[2:]]
    for path in sorted(Path(sys.argv[1]).iterdir()):
        if path.is_symlink() or not path.is_file():
            continue
        data = path.read_bytes()
        if data[:4] != b"Xcur":
            sys.exit(f"{path}: not an Xcursor file")
        frames = list(read_frames(data))
        have = {f[0] for f in frames}
        base = [f for f in frames if f[0] == max(have)]
        for size in sizes:
            if size not in have:
                frames += [scale_frame(f, size) for f in base]
        path.write_bytes(write_cursor(sorted(frames, key=lambda f: f[0])))


main()
