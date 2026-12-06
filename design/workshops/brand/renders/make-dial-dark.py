# Brand v16 (Dec 5): dial A from v15 (the F at the center, cut to the silver) on darker grounds.
# Noah, Dec 5: "Darker background, and then we can just go with the first one."
# The generator drew the dial's teeth unevenly, with outlines too faint in places to cut along. So the face and the
# silver ring are kept from the photograph, and the thin band of teeth (about 10 pixels) is drawn again on the
# dark ground: 78 even teeth, each taking its metal, grain and light from the ring right beside it, shaded by which
# way its sides face the light from above. Everything outside is darkened as if the paper were darker, as
# make-dark.py does for the plate, so the photograph's shadow carries over.
# Run from this folder, after make-dial-f.py: python3 make-dial-dark.py
from PIL import Image
import math

SRC = Image.open('dial-f-a.png').convert('RGB')
W = SRC.width
CX, CY = 511.0, 467.5
R_CORE = 205.0          # the silver ring ends here; the teeth start here
R_TIP = 214.5           # the teeth end here
R_REF = 220.0           # the ground just outside the teeth, for the band between them
R_BAND = 223.0          # the band that's drawn again
TEETH = 78
SUB = 3                 # samples per pixel along each side, for smooth edges
sp = SRC.load()


def bilinear(x, y):
    x0, y0 = int(x), int(y)
    fx, fy = x - x0, y - y0
    out = []
    for c in range(3):
        a, b = sp[x0, y0][c], sp[x0 + 1, y0][c]
        d, e = sp[x0, y0 + 1][c], sp[x0 + 1, y0 + 1][c]
        out.append((a * (1 - fx) + b * fx) * (1 - fy) + (d * (1 - fx) + e * fx) * fy)
    return out


def tooth(t):
    """Where angle t falls on a tooth: (outer radius there, which part: 'rise', 'top', 'fall' or 'root')."""
    ph = (t / (2 * math.pi) * TEETH) % 1
    h = R_TIP - R_CORE
    if ph < 0.32:
        return R_CORE + h * ph / 0.32, 'rise'
    if ph < 0.5:
        return R_TIP, 'top'
    if ph < 0.82:
        return R_TIP - h * (ph - 0.5) / 0.32, 'fall'
    return R_CORE, 'root'


def build(mult_at):
    """The dial on a darker ground. mult_at(x, y) gives the ground's darkening there, 0 to 1."""
    out = SRC.copy()
    op = out.load()
    # outside the dial: the photograph darkened
    for y in range(W):
        for x in range(W):
            r = math.hypot(x - CX, y - CY)
            if r > R_CORE - 1:
                k = mult_at(x, y)
                c = sp[x, y]
                op[x, y] = (round(c[0] * k), round(c[1] * k), round(c[2] * k))
    # the band of teeth, drawn again
    for y in range(int(CY - R_BAND) - 1, int(CY + R_BAND) + 2):
        for x in range(int(CX - R_BAND) - 1, int(CX + R_BAND) + 2):
            r0 = math.hypot(x - CX, y - CY)
            if r0 < R_CORE - 1.5 or r0 > R_BAND:
                continue
            acc = [0.0, 0.0, 0.0]
            for sy in range(SUB):
                for sx in range(SUB):
                    px_, py_ = x + (sx + 0.5) / SUB - 0.5, y + (sy + 0.5) / SUB - 0.5
                    dx, dy = px_ - CX, py_ - CY
                    r = math.hypot(dx, dy)
                    t = math.atan2(dy, dx)
                    ux, uy = dx / r, dy / r                       # outward
                    if r < R_CORE:                                # the ring itself, from the photograph
                        col = bilinear(px_, py_)
                    else:
                        edge_r, part = tooth(t)
                        if r <= edge_r:
                            # metal: the ring's own grain and light, from a little way in, at the same angle
                            rs = 196 + (r - R_CORE) * 0.5
                            col = bilinear(CX + ux * rs, CY + uy * rs)
                            if part in ('rise', 'fall'):
                                # a side faces along the rim; it's lit when that way points up the frame
                                ty = ux if part == 'fall' else -ux
                                f = 0.5 + 0.32 * max(0.0, -ty)
                            elif part == 'top':
                                f = 0.86
                            else:
                                f = 0.82
                            f *= 0.8 + 0.2 * min(1.0, (edge_r - r) / 2.5)   # a slight bevel toward the edge
                            if edge_r - r < 0.9:                  # the thin dark outline along each tooth
                                f *= 0.62
                            col = [v * f for v in col]
                        else:
                            # ground between the teeth: the photograph's ground just outside them, darkened
                            gx, gy = CX + ux * R_REF, CY + uy * R_REF
                            g = bilinear(gx, gy)
                            k = mult_at(int(gx), int(gy)) * (0.8 if r < R_TIP + 1 else 0.9)
                            col = [v * k for v in g]
                    for c in range(3):
                        acc[c] += col[c]
            n = SUB * SUB
            op[x, y] = tuple(round(v / n) for v in acc)
    return out


def flat(level):
    k = level / 255
    return lambda x, y: k


POOL = Image.radial_gradient('L').resize((W, W), Image.LANCZOS).load()


def pool(center, edge_level):
    def k(x, y):
        v = POOL[min(W - 1, max(0, x)), min(W - 1, max(0, y))]
        return (center + (edge_level - center) * min(1, (v / 200) ** 1.6)) / 255
    return k


OUT = {
    'dial-dark-a': build(flat(80)),     # slate
    'dial-dark-b': build(flat(34)),     # near black
    'dial-dark-c': build(pool(70, 6)),  # black, with a pool of light behind the dial
}
for name, img in OUT.items():
    img.save(f'{name}.jpg', quality=92)
    print(name)

# Brand v17 (Dec 5): the dial with no F, its screw back at the center, on near black.
# Noah, Dec 5: "Honestly, let's lose the F. I don't like it."
SRC = Image.open('dial.png').convert('RGB')
sp = SRC.load()
build(flat(28)).save('dial-dark-plain.jpg', quality=92)  # 28: the generator's near black, about #161616
print('dial-dark-plain')
