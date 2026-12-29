"""Рисует иконки приложения: спираль из зёрен. Нужен Pillow."""
import math, pathlib
from PIL import Image, ImageDraw
ROOT = pathlib.Path(__file__).resolve().parent.parent
PINE, GOLD, PALE = (18, 59, 52, 255), (240, 177, 60, 255), (111, 160, 145, 255)
S = 2048

def grains(img, scale):
    for i in range(1, 33):
        a = i * 2.399963229728653
        r = math.sqrt(i) * S * 0.0635 * scale
        g = S * 0.047 * scale * (0.72 + 0.28 * i / 32)
        box = int(g * 3)
        t = Image.new('RGBA', (box * 2, box * 2))
        ImageDraw.Draw(t).ellipse((box - g * 1.15, box - g * .7, box + g * 1.15, box + g * .7), fill=GOLD if i <= 21 else PALE)
        t = t.rotate(-math.degrees(a), resample=Image.BICUBIC)
        img.alpha_composite(t, (int(S / 2 + math.cos(a) * r) - box, int(S / 2 + math.sin(a) * r) - box))
    return img

def save(img, path, n):
    p = ROOT / path
    p.parent.mkdir(parents=True, exist_ok=True)
    img.resize((n, n), Image.LANCZOS).save(p)

full = grains(Image.new('RGBA', (S, S), PINE), 1.0)
mask = Image.new('L', (S, S))
ImageDraw.Draw(mask).rounded_rectangle((0, 0, S - 1, S - 1), S * .22, fill=255)
rounded = Image.new('RGBA', (S, S)); rounded.paste(full, (0, 0), mask)
safe = grains(Image.new('RGBA', (S, S), PINE), .8)
fg = grains(Image.new('RGBA', (S, S)), .66)
for d, k in dict(mdpi=1, hdpi=1.5, xhdpi=2, xxhdpi=3, xxxhdpi=4).items():
    res = f'android/app/src/main/res/mipmap-{d}/'
    save(rounded, res + 'ic_launcher.png', int(48 * k))
    save(fg, res + 'ic_launcher_foreground.png', int(108 * k))
for n in (192, 512):
    save(rounded, f'web/icons/Icon-{n}.png', n)
    save(safe, f'web/icons/Icon-maskable-{n}.png', n)
save(rounded, 'web/favicon.png', 64)
