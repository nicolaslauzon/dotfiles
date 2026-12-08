#!/usr/bin/env python3
"""Où est Charlie? Fill the screen with a crowd of same-size faces and hide one Charlie.

Usage: charlie.py <output.png>
"""
import os
import random
import re
import subprocess
import sys

from PIL import Image

ASSETS = os.path.expanduser("~/.config/i3/charlie")
SPACING = 105  # faces are 140px tall, so neighbours overlap a little
JITTER = 30
BACKGROUND = (20, 20, 24, 255)


def monitors():
    """Visible monitor rectangles (x, y, w, h) from xrandr."""
    out = subprocess.run(["xrandr", "--listmonitors"], capture_output=True, text=True).stdout
    return [tuple(map(int, (x, y, w, h)))
            for w, h, x, y in re.findall(r"(\d+)/\d+x(\d+)/\d+\+(\d+)\+(\d+)", out)]


def variants(path):
    face = Image.open(path).convert("RGBA")
    out = []
    for img in (face, face.transpose(Image.FLIP_LEFT_RIGHT)):
        for angle in (-8, 0, 8):
            out.append(img.rotate(angle, resample=Image.BILINEAR))
    return out


def paste(canvas, img, x, y):
    # alpha_composite refuses negative offsets, so crop off the part above/left of the canvas.
    sx, sy = max(0, -x), max(0, -y)
    if sx < img.width and sy < img.height:
        canvas.alpha_composite(img, (max(x, 0), max(y, 0)), (sx, sy))


def main(out_path):
    rects = monitors()
    width = max(x + w for x, y, w, h in rects)
    height = max(y + h for x, y, w, h in rects)
    canvas = Image.new("RGBA", (width, height), BACKGROUND)
    crowd = variants(f"{ASSETS}/face_crowd0.png") + variants(f"{ASSETS}/face_crowd1.png")
    charlie = random.choice(variants(f"{ASSETS}/face_charlie.png"))

    # A jittered grid per monitor: dense and slightly overlapping, but not regular.
    spots, charlie_spots = [], []
    for x0, y0, w, h in rects:
        for y in range(y0, y0 + h, SPACING):
            for x in range(x0 + (y // SPACING % 2) * SPACING // 2, x0 + w, SPACING):
                spots.append((x + random.randint(-JITTER, JITTER), y + random.randint(-JITTER, JITTER)))
                # Charlie stays fully on screen and out from under the unlock ring.
                if (x0 + 80 < x < x0 + w - 80 and y0 + 80 < y < y0 + h - 80
                        and (abs(x - x0 - w / 2) > 250 or abs(y - y0 - h / 2) > 250)):
                    charlie_spots.append(spots[-1])
    random.shuffle(spots)

    hidden = random.choice(charlie_spots)
    drawn = False
    for x, y in spots:
        is_charlie = (x, y) == hidden
        # Faces drawn after Charlie may overlap his edge but never cover his face.
        if drawn and abs(x - hidden[0]) < 45 and abs(y - hidden[1]) < 45:
            continue
        drawn = drawn or is_charlie
        face = charlie if is_charlie else random.choice(crowd)
        paste(canvas, face, x - face.width // 2, y - face.height // 2)

    canvas.convert("RGB").save(out_path, compress_level=1)


if __name__ == "__main__":
    main(sys.argv[1])
