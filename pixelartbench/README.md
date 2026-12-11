# Pixel sprite playground

Edit `sprite.txt`, then run from this folder:

```sh
python3 render.py
```

This writes `sprite.png` at native resolution. Python 3 is the only requirement.
To render another pair:

```sh
python3 render.py other-sprite.txt other-palette.json -o other.png
```

Each character is one pixel. Rows must have equal width. Symbols are case-sensitive;
`palette.json` maps each symbol to `[red, green, blue, alpha]`, with values from
0 to 255. In the sample, `.` is transparent (alpha 0). Edit the grid to change
shapes; edit the palette to change colors. Every used symbol needs a palette entry.

The sample is scout image. The renderer writes exactly the supplied pixels,
with no resizing, cleanup, generation, or extra outputs.
Zoom with nearest-neighbor scaling when inspecting the tiny PNG.

# Samples
Check sample/ directory. Dont look on other files or directories.
