# Brand v14 (Dec 5): the plate render (plate.png, from Figma's image generator) on darker grounds.
# Noah, Dec 5: "I like the plate because it has 12 on it, but again, a little on the nose. Maybe try it with a darker background."
# The plate is cut out along its own outline (a stadium 511 by 326, measured from the render) and left as it is.
# Everything else, the window included, is darkened as if the paper under it were darker: each pixel is scaled,
# so the photo's own shadow and the shading inside the window carry over.
# Run from this folder: python3 make-dark.py
from PIL import Image, ImageChops, ImageDraw, ImageFilter

SRC = Image.open('plate.png').convert('RGB')
W = SRC.width
SS = 4  # supersampling for a smooth edge

# the plate: x 255.5 to 766.5, y 330.5 to 656.5, ends of radius 163; the window: center (511, 497), radius 80
m = Image.new('L', (W * SS, W * SS), 0)
d = ImageDraw.Draw(m)
d.rounded_rectangle([255.5 * SS, 330.5 * SS, 766.5 * SS, 656.5 * SS], radius=163 * SS, fill=255)
d.ellipse([(511 - 80) * SS, (497 - 80) * SS, (511 + 80) * SS, (497 + 80) * SS], fill=0)
PLATE = m.resize((W, W), Image.LANCZOS)


def ground(level):
    """A flat multiplier: the paper's lightness as a share of the render's (about 205)."""
    return Image.new('RGB', (W, W), (level,) * 3)


def pool(center, edge):
    """A pool of light: brighter behind the plate, falling off toward the corners."""
    g = Image.radial_gradient('L').resize((W, W), Image.LANCZOS)  # 0 at the center, 255 at the edge
    g = g.point(lambda v: round(center + (edge - center) * min(1, (v / 200) ** 1.6)))
    return Image.merge('RGB', (g, g, g))


def darken(mult):
    dark = ImageChops.multiply(SRC, mult)
    return Image.composite(SRC, dark, PLATE)


def quiet12(img, keep=0.2):
    """Cover the 12 with plain plate mirrored from the left, then lay a faint 12 back over it."""
    box = (638, 466, 696, 520)
    src = SRC.crop((1022 - box[2], box[1], 1022 - box[0], box[3])).transpose(Image.FLIP_LEFT_RIGHT)
    # match the patch's tone to the plate around the 12
    ring = SRC.crop((box[0] - 6, box[1], box[0], box[3])).convert('L')
    want = sum(ring.getdata()) / (ring.width * ring.height)
    have_px = src.convert('L')
    have = sum(have_px.getdata()) / (have_px.width * have_px.height)
    src = src.point(lambda v: max(0, min(255, round(v + want - have))))
    feather = Image.new('L', src.size, 0)
    ImageDraw.Draw(feather).rounded_rectangle([4, 4, src.width - 5, src.height - 5], radius=10, fill=255)
    feather = feather.filter(ImageFilter.GaussianBlur(3))
    out = img.copy()
    out.paste(src, box[:2], feather)
    # the 12's own strokes, from the render, at a fraction of their contrast
    strokes = SRC.crop(box).convert('L').point(lambda v: max(0, min(255, round((v - 70) * 255 / 150))))
    faint = Image.blend(out.crop(box), SRC.crop(box), keep)
    out.paste(faint, box[:2], strokes)
    return out


OUT = {
    'plate-dark-a': darken(ground(80)),     # slate: the paper at about a third
    'plate-dark-b': darken(ground(34)),     # near black
    'plate-dark-c': darken(pool(70, 6)),    # black, with a pool of light behind the plate
}
OUT['plate-dark-d'] = quiet12(OUT['plate-dark-b'])  # near black, the 12 quieter

for name, img in OUT.items():
    img.save(f'{name}.jpg', quality=92)
    print(name)
