# Brand v18 (Dec 5): the tree, round 12's photograph, as the icon: the whole frame at its own proportions (3 by 4),
# with no border, centered on near black, at three sizes.
# Noah, Dec 5: "Oh, honestly, if that's a question, in that case, let's just use a tree photo. You know, the black and
# white one with the bark and the tree stem? Let's just put that on the icon. Like, let's just make that the icon
# itself, as its dimension sizes within a dark background"
# The photograph is Noah's own, from Flicker Lab on December 3, developed by our engine in Mono
# (design/photos/lab/lab15__mono.jpg), so the icon is ours outright.
# Run from this folder: python3 make-tree.py
from PIL import Image

PHOTO = Image.open('../../../photos/lab/lab15__mono.jpg').convert('RGB')   # 900 by 1200
GROUND = (22, 22, 22)   # near black, #161616, as the camera-part renders
SIZES = {'tree-a': 880, 'tree-b': 760, 'tree-c': 620}   # the photo's height in a 1024 icon

for name, h in SIZES.items():
    w = round(h * PHOTO.width / PHOTO.height)
    icon = Image.new('RGB', (1024, 1024), GROUND)
    icon.paste(PHOTO.resize((w, h), Image.LANCZOS), ((1024 - w) // 2, (1024 - h) // 2))
    icon.save(f'{name}.jpg', quality=92)
    icon.save(f'{name}.png')
    print(name, w, h)
