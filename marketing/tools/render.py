#!/usr/bin/env python3
"""Render a reel: a shot list and a voice track into a 1080 by 1920 video.

    python3 marketing/tools/render.py marketing/days/<date>/shots.json

shots.json:
    {"voice": "voice.aiff", "out": "reel.mp4",
     "shots": [{"image": "design/photos/lab/lab03__day.jpg", "seconds": 4, "caption": "Few words", "move": "in"}]}

Image paths are from the project root; voice and out are next to shots.json. Each shot is a slow push in or pull out
on one of our photographs, with a short dissolve between shots and the caption set in EB Garamond (Georgia until EB
Garamond is installed), upright, never italic. If there's a voice, the shots stretch to its length. Needs Pillow and
ffmpeg.
"""
import glob, json, os, subprocess, sys, textwrap
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H, FPS = 1080, 1920, 30
OVERSIZE = 1.5          # each shot is cut at 1.5x so the move stays sharp
ZOOM = 1.08             # how far a push in travels over the shot
DISSOLVE = 0.5          # seconds between shots
TAIL = 0.8              # seconds of picture after the voice ends
CAPTION_Y = 0.66        # caption centre, as a share of the height: clear of Instagram's buttons in the bottom fifth
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))


def font(size):
    for pattern in ['~/Library/Fonts/EBGaramond*Regular*.ttf', '/Library/Fonts/EBGaramond*Regular*.ttf',
                    '~/Library/Fonts/EBGaramond*.ttf', '/Library/Fonts/EBGaramond*.ttf']:
        found = [f for f in glob.glob(os.path.expanduser(pattern)) if 'Italic' not in f]
        if found:
            return ImageFont.truetype(sorted(found)[0], size)
    return ImageFont.truetype('/System/Library/Fonts/Supplemental/Georgia.ttf', size)


def cover(path):
    """The photograph cut to 9:16 at OVERSIZE, centred."""
    img = Image.open(path).convert('RGB')
    tw, th = int(W * OVERSIZE), int(H * OVERSIZE)
    scale = max(tw / img.width, th / img.height)
    img = img.resize((round(img.width * scale), round(img.height * scale)), Image.LANCZOS)
    x, y = (img.width - tw) // 2, (img.height - th) // 2
    return img.crop((x, y, x + tw, y + th))


def caption_layer(text):
    """The caption on a clear layer, with a soft shadow so it reads on any photograph."""
    layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    if not text:
        return layer
    f = font(64)
    lines = textwrap.wrap(text, width=24)
    lh = 78
    top = int(H * CAPTION_Y) - lh * len(lines) // 2
    shadow = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    ds, dt = ImageDraw.Draw(shadow), ImageDraw.Draw(layer)
    for i, line in enumerate(lines):
        w = dt.textlength(line, font=f)
        pos = ((W - w) / 2, top + i * lh)
        ds.text(pos, line, font=f, fill=(0, 0, 0, 170))
        dt.text(pos, line, font=f, fill=(242, 240, 235, 255))
    shadow = shadow.filter(ImageFilter.GaussianBlur(10))
    return Image.alpha_composite(shadow, layer)


def frame(base, t, move):
    """One frame of a shot at t (0 to 1) through its move."""
    z = {'in': 1 + (ZOOM - 1) * t, 'out': ZOOM - (ZOOM - 1) * t}.get(move, 1.0)
    bw, bh = base.width / z, base.height / z
    x0, y0 = (base.width - bw) / 2, (base.height - bh) / 2
    return base.resize((W, H), Image.BICUBIC, box=(x0, y0, x0 + bw, y0 + bh))


def duration(path):
    out = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', path],
                         capture_output=True, text=True, check=True).stdout
    return float(out.strip())


def main(spec_path):
    here = os.path.dirname(os.path.abspath(spec_path))
    spec = json.load(open(spec_path))
    shots = spec['shots']
    voice = os.path.join(here, spec['voice']) if spec.get('voice') else None
    out = os.path.join(here, spec.get('out', 'reel.mp4'))

    total = sum(s['seconds'] for s in shots)
    if voice and os.path.exists(voice):
        target = duration(voice) + TAIL
        for s in shots:
            s['seconds'] *= target / total
        total = target

    prepared = [(cover(os.path.join(ROOT, s['image'])), caption_layer(s.get('caption', '')), s) for s in shots]

    cmd = ['ffmpeg', '-y', '-v', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}', '-r', str(FPS),
           '-i', '-']
    if voice and os.path.exists(voice):
        cmd += ['-i', voice, '-af', 'apad', '-c:a', 'aac', '-b:a', '128k', '-shortest']  # pad the voice so the picture sets the length
    cmd += ['-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '18', '-preset', 'medium', '-movflags', '+faststart',
            '-vf', f'fade=in:0:{FPS // 2},fade=out:st={total - 0.6:.2f}:d=0.6', out]
    ff = subprocess.Popen(cmd, stdin=subprocess.PIPE)

    starts, acc = [], 0.0
    for _, _, s in prepared:
        starts.append(acc)
        acc += s['seconds']

    def shot_at(i, t_abs):
        base, cap, s = prepared[i]
        t = min(max((t_abs - starts[i]) / s['seconds'], 0), 1)
        img = frame(base, t, s.get('move', 'in')).convert('RGBA')
        return Image.alpha_composite(img, cap)

    n = int(round(total * FPS))
    for k in range(n):
        t_abs = k / FPS
        i = max(j for j, st in enumerate(starts) if st <= t_abs) if t_abs >= 0 else 0
        img = shot_at(i, t_abs)
        # dissolve into the next shot over the last DISSOLVE seconds of this one
        end = starts[i] + prepared[i][2]['seconds']
        if i + 1 < len(prepared) and t_abs > end - DISSOLVE:
            a = (t_abs - (end - DISSOLVE)) / DISSOLVE
            img = Image.blend(img, shot_at(i + 1, t_abs), a)
        ff.stdin.write(img.convert('RGB').tobytes())
    ff.stdin.close()
    if ff.wait() != 0:
        sys.exit('ffmpeg failed')
    print(out, f'{total:.1f} seconds')


if __name__ == '__main__':
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
