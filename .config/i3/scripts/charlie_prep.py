#!/usr/bin/env python3
"""One-off: cut the faces out of ~/.config/i3/charlie/{crowd0,crowd1,charlie}.png.

Writes face_*.png: head only, rounded under the chin, white-balanced to a common
neutral tone and all the same height. Rerun after changing a source picture.
"""
import os

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ASSETS = os.path.expanduser("~/.config/i3/charlie")
HEIGHT = 140
# crop box around the head, chin x as a fraction of the crop width
FACES = {
    "crowd0": ((60, 0, 172, 106), 0.72),
    "crowd1": ((46, 0, 252, 230), 0.68),
    "charlie": ((100, 0, 376, 288), 0.70),
}


def cut(name, box, chin_x):
    im = Image.open(f"{ASSETS}/{name}.png").convert("RGBA").crop(box)
    w, h = im.size
    # Ellipse whose lower edge runs just under the jaw, centred on the chin;
    # its top extends far above the crop so the hair is untouched.
    mask = Image.new("L", (w, h), 0)
    rx = w * 0.75
    ImageDraw.Draw(mask).ellipse((chin_x * w - rx, -h * 1.2, chin_x * w + rx, h), fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(1.5))
    im.putalpha(ImageChops.multiply(im.getchannel("A"), mask))
    im = im.crop(im.getchannel("A").getbbox())
    return im.resize((int(im.width * HEIGHT / im.height), HEIGHT), Image.LANCZOS)


def channel_means(im):
    a = np.asarray(im, dtype=np.float32)
    opaque = a[..., 3] > 200
    return a[opaque][:, :3].mean(axis=0)


faces = {name: cut(name, *spec) for name, spec in FACES.items()}
means = {name: channel_means(im) for name, im in faces.items()}
# Shared target: the faces' average brightness, with the channels' ratios set to
# the mean skin tone across all three, so no face stands out by its tint.
target = np.mean(list(means.values()), axis=0)

for name, im in faces.items():
    a = np.asarray(im, dtype=np.float32).copy()
    a[..., :3] *= target / means[name]
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(f"{ASSETS}/face_{name}.png")
    print(name, means[name].round(1), "->", target.round(1))
