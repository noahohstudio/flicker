# Brand v15 (Dec 5): the dial render (dial.png, from Figma's image generator) with an F cut into it.
# Noah, Dec 5: "Can we try more renditions of the actual dial itself with the 12 kind of stops and maybe like an
# engraved F or something that's like less just on top or plastered on but a little bit more built in?"
# The twelve marks on the dial are cut through its black face to the silver underneath, so the F is cut the same
# way, into the photograph, lit from above like everything else in it. The F is EB Garamond, upright.
# Run from this folder: python3 make-dial-f.py
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont
import random

SRC = Image.open('dial.png').convert('RGB')
W = SRC.width
CX, CY = 511.5, 467.5          # the center of the black face; its radius is about 186
SCREW = (511, 471, 46)         # the center screw and its shadow: x, y, radius
FONT = '/Applications/Wispr Flow.app/Contents/Resources/assets/fonts/EBGaramond/EBGaramond-VariableFont_wght.ttf'
SS = 4
random.seed(12)


def glyph(cap, cx, cy, weight=500):
    """The F as a mask, its cap height `cap` pixels, centered on (cx, cy)."""
    f = ImageFont.truetype(FONT, cap * SS * 1.5)
    f.set_variation_by_axes([weight])
    x0, y0, x1, y1 = f.getbbox('F')
    scale = cap * SS / (y1 - y0)
    f = ImageFont.truetype(FONT, cap * SS * 1.5 * scale)
    f.set_variation_by_axes([weight])
    x0, y0, x1, y1 = f.getbbox('F')
    m = Image.new('L', (W * SS, W * SS), 0)
    # optical center: the F's arms sit to the right, so nudge it left a touch
    ImageDraw.Draw(m).text((cx * SS - (x0 + x1) / 2 - 0.04 * (x1 - x0), cy * SS - (y0 + y1) / 2), 'F', font=f, fill=255)
    return m.resize((W, W), Image.LANCZOS)


def shift(m, dx, dy):
    return ImageChops.offset(m, dx, dy)


def grain(level, spread):
    """A bead-blasted surface: fine noise around one tone."""
    n = Image.effect_noise((W, W), spread).filter(ImageFilter.GaussianBlur(0.6))
    return n.point(lambda v: max(0, min(255, round(level + (v - 128) * 0.5))))


def no_screw(img):
    """Cover the screw with the face around it, taken from either side at the same height."""
    x, y, r = SCREW
    box = (x - r - 4, y - r - 4, x + r + 4, y + r + 4)
    left = img.crop((box[0] - 96, box[1], box[2] - 96, box[3]))
    right = img.crop((box[0] + 96, box[1], box[2] + 96, box[3]))
    patch = Image.blend(left, right, 0.5)
    feather = Image.new('L', patch.size, 0)
    ImageDraw.Draw(feather).ellipse([6, 6, patch.width - 7, patch.height - 7], fill=255)
    feather = feather.filter(ImageFilter.GaussianBlur(4))
    out = img.copy()
    out.paste(patch, box[:2], feather)
    return out


def silver_cut(img, m):
    """Cut through the black to the silver, like the twelve marks: bright metal, a shadowed upper wall."""
    silver = Image.merge('RGB', [grain(208, 40)] * 3)
    out = Image.composite(silver, img, m)
    # the upper wall of the cut is in shadow, the lower one catches the light
    upper = ImageChops.subtract(m, shift(m, 0, 2)).filter(ImageFilter.GaussianBlur(0.5))
    lower = ImageChops.subtract(m, shift(m, 0, -1)).filter(ImageFilter.GaussianBlur(0.4))
    out = Image.composite(Image.new('RGB', (W, W), (120, 120, 120)), out, upper.point(lambda v: v * 0.8))
    out = Image.composite(Image.new('RGB', (W, W), (236, 236, 234)), out, lower.point(lambda v: v * 0.6))
    return out


def deep_cut(img, m):
    """Cut into the black and left black: a darker floor, a lit lower wall, a shadowed upper wall."""
    floor = ImageChops.multiply(img, Image.new('RGB', (W, W), (150, 150, 150)))
    out = Image.composite(floor, img, m)
    upper = ImageChops.subtract(m, shift(m, 0, 3)).filter(ImageFilter.GaussianBlur(0.8))
    lower = ImageChops.subtract(m, shift(m, 0, -2)).filter(ImageFilter.GaussianBlur(0.6))
    out = Image.composite(Image.new('RGB', (W, W), (6, 6, 6)), out, upper.point(lambda v: v * 0.85))
    out = Image.composite(Image.new('RGB', (W, W), (150, 150, 148)), out, lower.point(lambda v: v * 0.75))
    return out


def no_top_mark(img):
    """Take away the mark at 12 o'clock, covering it with the face beside it."""
    box = (500, 286, 524, 332)
    left = img.crop((box[0] - 30, box[1], box[2] - 30, box[3]))
    right = img.crop((box[0] + 30, box[1], box[2] + 30, box[3]))
    patch = Image.blend(left, right, 0.5)
    feather = Image.new('L', patch.size, 0)
    ImageDraw.Draw(feather).rectangle([3, 3, patch.width - 4, patch.height - 4], fill=255)
    out = img.copy()
    out.paste(patch, box[:2], feather.filter(ImageFilter.GaussianBlur(1.5)))
    return out


OUT = {
    # A: the F at the center, in place of the screw, cut through to the silver like the marks
    'dial-f-a': silver_cut(no_screw(SRC), glyph(104, CX, CY)),
    # B: the same F, cut deep into the black and left black
    'dial-f-b': deep_cut(no_screw(SRC), glyph(118, CX, CY, 560)),
    # C: the F as the first stop, in place of the mark at 12 o'clock; the screw stays
    'dial-f-c': silver_cut(no_top_mark(SRC), glyph(36, CX, 309, 560)),
}

for name, img in OUT.items():
    img.save(f'{name}.jpg', quality=92)
    print(name)
OUT['dial-f-a'].save('dial-f-a.png')  # kept lossless for make-dial-dark.py
