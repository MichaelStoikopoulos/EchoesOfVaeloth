"""Generate seamless packed slate maps for the Sluice. Run with numpy, scipy and Pillow."""
from pathlib import Path
import numpy as np
from scipy.ndimage import zoom, gaussian_filter
from PIL import Image

out = Path(__file__).resolve().parents[1]
rng = np.random.default_rng(746)
n = 1024
y, x = np.indices((n, n), dtype=np.float32) / n


def noise(size):
    grid = rng.normal(size=(size, size)).astype(np.float32)
    return zoom(grid, n / size, mode="grid-wrap", grid_mode=True)


def save(name, *channels):
    data = np.stack(channels, axis=-1).clip(0, 1)
    Image.fromarray((data * 255).astype(np.uint8)).save(out / (name + ".png"))


def warp():
    return .002 * noise(15) + .0013 * noise(60) + .0007 * noise(320)


# Offset courses of individually worn flags, with scattered chips in the seams.
u, v = x + warp(), y + warp()
row = np.floor(v * 8).astype(int)
offset = rng.random(8)[row % 8]
col = np.floor(u * 6 + offset).astype(int)
tile = rng.normal(size=(8, 6))[row % 8, col % 6]
dx = (.5 - abs((u * 6 + offset) % 1 - .5)) / 6
dy = (.5 - abs(v * 8 % 1 - .5)) / 8
grain = noise(512)
strata = noise(10) + .6 * noise(26) + .4 * noise(65) + .24 * noise(200)
edge = np.minimum(dx, dy) - .002 * np.maximum(0, noise(85)) - .001 * grain
bevel = np.clip((edge - .0006) * 112, 0, 1)
vein = np.exp(-abs(strata + tile) * 14)
pits = np.maximum(0, grain - 1.25)
height = bevel * 5 + strata * .62 + .18 * grain - .58 * pits - .4 * vein
gy, gx = np.gradient(gaussian_filter(height, .82, mode="wrap"))
norm = np.sqrt(gx**2 + gy**2 + 1)
light = (.55 + .06 * tile + .066 * strata + .05 * grain - .1 * pits - .08 * vein)
save("flags", .5 - .5 * gx / norm, .5 + .5 * gy / norm, light * (.23 + .77 * bevel**.5))
save("mineral", .5 + .16 * strata, .5 + .16 * grain, .5 + .19 * noise(6) + .08 * noise(22))
