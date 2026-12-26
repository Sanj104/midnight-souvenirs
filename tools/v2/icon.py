"""Paints the app icon from a portrait with a clear background: icon.py portrait.png game_folder"""
import sys, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
N = 1024
random.seed(5)

def sky():
    y = np.linspace(0, 1, N)[:, None]; stops = [(0, (16, 18, 66)), (.45, (58, 44, 138)), (.72, (196, 84, 150)), (.86, (255, 168, 120)), (1, (255, 196, 130))]
    im = np.zeros((N, N, 3), float)
    for c in range(3): im[..., c] = np.interp(y, [s[0] for s in stops], [s[1][c] for s in stops])
    return Image.fromarray(im.astype('uint8')).convert('RGBA')

def back():
    im = sky(); d = ImageDraw.Draw(im)
    for i in range(70):
        x, y, r = random.random() * N, random.random() ** 1.4 * N * .62, random.choice([1.5, 2, 2, 3, 4.5]); d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 250, 225, 230))
    glow = Image.new('RGBA', (N, N)); g = ImageDraw.Draw(glow); cx, cy, r = 560, 420, 330
    g.ellipse([cx - r - 50, cy - r - 50, cx + r + 50, cy + r + 50], fill=(255, 226, 150, 150)); im.alpha_composite(glow.filter(ImageFilter.GaussianBlur(60)))
    moon = Image.new('RGBA', (N, N)); g = ImageDraw.Draw(moon); g.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(255, 232, 160, 255))
    for x, y, q in ((-170, -120, 60), (120, -210, 38), (210, 40, 52), (-60, 190, 44), (-230, 70, 30)): g.ellipse([cx + x - q, cy + y - q, cx + x + q, cy + y + q], fill=(250, 214, 130, 255))
    im.alpha_composite(moon)
    d = ImageDraw.Draw(im); h = 800
    d.rectangle([0, h, N, N], fill=(38, 74, 150, 255))
    for i in range(26):
        y = h + 8 + i * 9; w = 30 + random.random() * 150; x = 560 + (random.random() - .5) * (160 + i * 16); d.rounded_rectangle([x - w / 2, y, x + w / 2, y + 5], 3, fill=(255, 214, 150, 210))
    def palm(x, y, s, lean):
        top = (x + lean * s, y - s); w = s * .035
        for k in range(24):
            u = k / 23; px = x + lean * s * u * u; py = y - s * u; d.ellipse([px - w * (1.25 - .5 * u), py - w, px + w * (1.25 - .5 * u), py + w], fill=(20, 20, 58, 255))
        for a in (-170, -140, -105, -70, -38, -8, 20, 160):
            L = s * .52; pts = []; bk = []
            for k in range(13):
                u = k / 12; ang = math.radians(a); X = top[0] + math.cos(ang) * L * u; Y = top[1] + math.sin(ang) * L * u + L * .62 * u * u; t = s * .055 * math.sin(math.pi * min(1, u * 1.02 + .02)); pts.append((X, Y - t * .5)); bk.append((X, Y + t * (1.2 if k % 2 else .4)))
            d.polygon(pts + bk[::-1], fill=(20, 20, 58, 255))
    palm(150, 860, 470, .16); palm(905, 850, 330, -.14)
    d.ellipse([-260, 830, 420, 1120], fill=(20, 20, 58, 255)); d.ellipse([700, 835, 1300, 1120], fill=(20, 20, 58, 255))
    return im

def person(path, height, cx, bottom):
    p = Image.open(path).convert('RGBA'); p = p.crop(p.getbbox()); k = height / p.height; p = p.resize((round(p.width * k), round(height)), Image.LANCZOS)
    o = Image.new('RGBA', (N, N)); at = (round(cx - p.width / 2), round(bottom - height)); a = Image.new('L', (N, N)); a.paste(p.split()[3], at)
    fat = a.filter(ImageFilter.MaxFilter(17)).filter(ImageFilter.GaussianBlur(1.6))
    dark = Image.new('RGBA', (N, N), (12, 12, 44, 255)); dark.putalpha(fat.filter(ImageFilter.GaussianBlur(26)).point(lambda v: int(v * .75))); o.alpha_composite(dark)
    rim = Image.new('RGBA', (N, N), (255, 246, 220, 255)); rim.putalpha(fat); o.alpha_composite(rim); o.paste(p, at, p); return o

b = back(); full = b.copy(); full.alpha_composite(person(sys.argv[1], 860, 500, N + 8))
mask = Image.new('L', (N, N), 0); ImageDraw.Draw(mask).rounded_rectangle([0, 0, N - 1, N - 1], 210, fill=255); r = full.copy(); r.putalpha(mask)
G = sys.argv[2]; import os; os.makedirs(G + '/icons', exist_ok=True)
r.resize((512, 512), Image.LANCZOS).save(G + '/icon.png'); r.resize((192, 192), Image.LANCZOS).save(G + '/icons/main.png'); full.convert('RGB').resize((512, 512), Image.LANCZOS).save(G + '/icons/store.png')
# Android cuts its own shape: only the middle two thirds are sure to be seen
b.resize((432, 432), Image.LANCZOS).convert('RGB').save(G + '/icons/back.png'); person(sys.argv[1], 700, 508, N + 6).resize((432, 432), Image.LANCZOS).save(G + '/icons/front.png')
t = b.copy(); t.alpha_composite(person(sys.argv[1], 700, 508, N + 6)); m = Image.new('L', (N, N), 0); ImageDraw.Draw(m).ellipse([171, 171, 853, 853], fill=255); t.putalpha(m)
s = Image.new('RGB', (1000, 520), (236, 238, 242)); s.paste(r.resize((480, 480)), (10, 20), r.resize((480, 480))); q = t.crop((171, 171, 853, 853)).resize((400, 400)); s.paste(q, (550, 60), q); s.save('../shots/icon.png')
