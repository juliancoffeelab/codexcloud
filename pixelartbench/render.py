#!/usr/bin/env python3
"""Render a character matrix and RGBA palette as a native-size PNG."""

import argparse
import json
from pathlib import Path
import struct
import zlib


def render(sprite, palette, output):
    rows = sprite.read_text().splitlines()
    if not rows or not rows[0] or any(len(row) != len(rows[0]) for row in rows):
        raise ValueError("Sprite must be a nonempty rectangular grid")
    colors = json.loads(palette.read_text())
    if not isinstance(colors, dict):
        raise ValueError("Palette must be an object mapping symbols to RGBA arrays")
    for symbol, rgba in colors.items():
        if (
            len(symbol) != 1
            or not isinstance(rgba, list)
            or len(rgba) != 4
            or any(type(value) is not int or not 0 <= value <= 255 for value in rgba)
        ):
            raise ValueError(f"Invalid palette entry: {symbol!r}")
    missing = set("".join(rows)) - colors.keys()
    if missing:
        raise ValueError(f"Symbols missing from palette: {sorted(missing)!r}")

    # PNG scanlines start with filter byte 0 (no filtering).
    pixels = b"".join(
        b"\x00" + b"".join(bytes(colors[symbol]) for symbol in row)
        for row in rows
    )

    def chunk(kind, data):
        return (
            struct.pack(">I", len(data))
            + kind
            + data
            + struct.pack(">I", zlib.crc32(kind + data))
        )

    width, height = len(rows[0]), len(rows)
    header = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    output.write_bytes(
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", header)
        + chunk(b"IDAT", zlib.compress(pixels))
        + chunk(b"IEND", b"")
    )
    print(f"{output}: {width} x {height} RGBA")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sprite", type=Path, nargs="?", default=Path("sprite.txt"))
    parser.add_argument("palette", type=Path, nargs="?", default=Path("palette.json"))
    parser.add_argument("-o", "--output", type=Path, default=Path("sprite.png"))
    args = parser.parse_args()
    try:
        render(args.sprite, args.palette, args.output)
    except (OSError, ValueError) as error:
        parser.error(str(error))