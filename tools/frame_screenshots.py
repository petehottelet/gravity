"""Apply the README's rounded frame and shadow to native screenshot PNGs."""

import argparse
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter


ROOT = Path(__file__).resolve().parent.parent
PADDING = 80
RADIUS = 12
SHADOW_BLUR = 24
SHADOW_OFFSET = 12
SHADOW_OPACITY = 0.15


def frame(source_path):
    destination = source_path.with_stem(source_path.stem + "-framed")
    with Image.open(source_path) as image:
        source = image.convert("RGBA")
    width, height = source.size
    scale = 4
    mask = Image.new("L", (width * scale, height * scale))
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, width * scale - 1, height * scale - 1),
        radius=RADIUS * scale,
        fill=255,
    )
    mask = mask.resize(source.size, Image.Resampling.LANCZOS)
    mask = ImageChops.multiply(mask, source.getchannel("A"))
    canvas_size = (width + PADDING * 2, height + PADDING * 2)
    shadow_mask = Image.new("L", canvas_size)
    shadow_mask.paste(mask, (PADDING, PADDING + SHADOW_OFFSET))
    shadow_mask = shadow_mask.filter(ImageFilter.GaussianBlur(SHADOW_BLUR))
    shadow_mask = shadow_mask.point(lambda value: round(value * SHADOW_OPACITY))
    result = Image.new("RGBA", canvas_size)
    result.putalpha(shadow_mask)
    foreground = source.copy()
    foreground.putalpha(mask)
    result.alpha_composite(foreground, (PADDING, PADDING))
    result.save(destination, format="PNG", optimize=True)

    with Image.open(destination) as saved:
        assert saved.mode == "RGBA" and not saved.info, "Unexpected PNG metadata"
        interior = (RADIUS, RADIUS, width - RADIUS, height - RADIUS)
        shifted = tuple(value + PADDING for value in interior)
        difference = ImageChops.difference(source.crop(interior), saved.crop(shifted))
        assert all(channel.getbbox() is None for channel in difference.split())
        alpha = saved.getchannel("A")
        for edge in (
            (0, 0, saved.width, 1),
            (0, saved.height - 1, saved.width, saved.height),
            (0, 0, 1, saved.height),
            (saved.width - 1, 0, saved.width, saved.height),
        ):
            assert alpha.crop(edge).getextrema() == (0, 0), "Clipped shadow"
    print(f"{destination.name}: {saved.width} x {saved.height}, {RADIUS}px corners")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sources", nargs="*", type=Path, help="Raw screenshot PNGs")
    args = parser.parse_args()
    sources = args.sources or sorted((ROOT / "docs").glob("readme-*.png"))
    for source in sources:
        if not source.stem.endswith("-framed"):
            frame(source)


if __name__ == "__main__":
    main()
