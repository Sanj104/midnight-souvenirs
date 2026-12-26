"""Paints the walls, ceilings and windows of the great insides (game/scripts/halls.gd).
   python tools/v2/halltex.py game/world [name ...]"""
import sys, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
OUT = sys.argv[1]; ONLY = sys.argv[2:]
S = 2                                   # painted at twice the size, then shrunk
def noise(w, h, cell, seed, oct=4):      # soft, seamless
    r = np.random.default_rng(seed); o = np.zeros((h, w)); a = 1.0; t = 0
    for k in range(oct):
        cy, cx = max(2, h // cell), max(2, w // cell); g = r.random((cy, cx)); g = np.pad(g, ((0, 1), (0, 1)), mode='wrap')
        y = np.linspace(0, cy, h, endpoint=False); x = np.linspace(0, cx, w, endpoint=False)
        yi, xi = y.astype(int), x.astype(int); fy, fx = y - yi, x - xi; fy = fy * fy * (3 - 2 * fy); fx = fx * fx * (3 - 2 * fx)
        a0 = g[yi][:, xi] * (1 - fx) + g[yi][:, xi + 1] * fx; a1 = g[yi + 1][:, xi] * (1 - fx) + g[yi + 1][:, xi + 1] * fx
        o += a * (a0 * (1 - fy[:, None]) + a1 * fy[:, None]); t += a; a *= .5; cell = max(2, cell // 2)
    return o / t
def save(im, n, q=84, wear=.16, seed=1, blot=None):
    w, h = im.size; a = np.asarray(im.convert('RGB').resize((w // S, h // S), Image.LANCZOS)).astype(float)
    if wear:
        k = 1 - wear * 1.3 + wear * 2 * noise(a.shape[1], a.shape[0], 128, seed) + wear * .5 * (noise(a.shape[1], a.shape[0], 8, seed + 9, 2) - .5); a = a * k[..., None]
    if blot:                             # places where the paint has fallen off
        m = np.clip((noise(a.shape[1], a.shape[0], 90, seed + 4) - .665) * 22, 0, 1)[..., None]; a = a * (1 - m) + np.array(blot) * m
    Image.fromarray(np.clip(a, 0, 255).astype('uint8')).save('%s/%s.jpg' % (OUT, n), quality=q); print(n, w // S, h // S)
def new(w, h, c): im = Image.new('RGB', (w * S, h * S), c); return im, Pen(ImageDraw.Draw(im))
class Pen:
    def __init__(s, d): s.d = d
    def poly(s, p, c): s.d.polygon([(x * S, y * S) for x, y in p], fill=c)
    def line(s, p, c, w): s.d.line([(x * S, y * S) for x, y in p], fill=c, width=int(w * S), joint='curve'); [s.disc(x, y, w / 2, c) for x, y in (p[0], p[-1])]
    def rect(s, x, y, x2, y2, c): s.d.rectangle([x * S, y * S, x2 * S - 1, y2 * S - 1], fill=c)
    def round(s, x, y, x2, y2, r, c): s.d.rounded_rectangle([x * S, y * S, x2 * S, y2 * S], r * S, fill=c)
    def disc(s, x, y, r, c, ry=None): ry = ry or r; s.d.ellipse([(x - r) * S, (y - ry) * S, (x + r) * S, (y + ry) * S], fill=c)
    def ring(s, x, y, r, c, w): s.d.ellipse([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], outline=c, width=int(w * S))
    def star(s, x, y, r, c, n=5, k=.42, a=-math.pi / 2): s.poly([(x + math.cos(a + i * math.pi / n) * (r if i % 2 == 0 else r * k), y + math.sin(a + i * math.pi / n) * (r if i % 2 == 0 else r * k)) for i in range(2 * n)], c)
ART = {}
def art(f): ART[f.__name__] = f; return f
@art
def tombwall():                          # a procession carries gifts to the sun boat
    im, p = new(1024, 512, '#e9d3a0'); R = random.Random(4)
    for y, c in ((0, '#b9502c'), (12, '#e9d3a0'), (18, '#2f6f86'), (30, '#e9d3a0'), (478, '#2f6f86'), (490, '#e9d3a0'), (496, '#b9502c')): p.rect(0, y, 1024, y + 12 if y != 496 else 512, c)
    for i in range(32): p.poly([(i * 32, 474), (i * 32 + 16, 446), (i * 32 + 32, 474)], ['#2f6f86', '#c88a2c', '#3f7a4c', '#b9502c'][i % 4])
    p.rect(0, 440, 1024, 444, '#7a4a26')
    skin, dark, gold, white = '#9a5232', '#2a1c18', '#d79a2e', '#f7efdc'
    def man(x, kilt, thing, woman=False):
        g = 440; sk = '#c07a45' if woman else skin
        p.poly([(x - 16, g), (x + 6, g), (x + 6, g - 6), (x - 6, g - 10), (x - 4, g - 96), (x - 20, g - 96)], sk); p.poly([(x + 14, g), (x + 38, g), (x + 38, g - 6), (x + 26, g - 10), (x + 14, g - 96), (x - 2, g - 96)], sk)
        if woman: p.poly([(x - 22, g - 14), (x + 30, g - 14), (x + 18, g - 210), (x - 18, g - 210)], white)
        else: p.poly([(x - 24, g - 80), (x + 30, g - 88), (x + 18, g - 156), (x - 18, g - 156)], white); p.poly([(x + 4, g - 156), (x + 20, g - 156), (x + 26, g - 92), (x + 8, g - 84)], kilt)
        p.poly([(x - 18, g - 154), (x + 18, g - 154), (x + 32, g - 226), (x - 32, g - 226)], sk if not woman else white); p.rect(x - 26, g - 228, x + 26, g - 214, kilt); p.rect(x - 22, g - 214, x + 22, g - 208, gold)
        p.rect(x - 7, g - 246, x + 9, g - 226, sk); p.disc(x + 4, g - 264, 21, sk, 25); p.poly([(x + 20, g - 272), (x + 31, g - 260), (x + 20, g - 254)], sk)
        p.poly([(x + 8, g - 294), (x - 10, g - 296), (x - 26, g - 276), (x - 30, g - 222), (x - 8, g - 222), (x - 6, g - 262), (x + 12, g - 280)], dark); p.rect(x - 24, g - 284, x + 18, g - 277, gold)
        p.poly([(x + 6, g - 270), (x + 20, g - 268), (x + 8, g - 263)], white); p.disc(x + 13, g - 267, 3, dark); p.line([(x + 3, g - 275), (x + 21, g - 274)], dark, 2.6)
        p.line([(x + 26, g - 218), (x + 44, g - 176), (x + 72, g - 196)], sk, 11); p.line([(x - 26, g - 218), (x - 34, g - 170), (x + 2, g - 164)], sk, 11)
        hx, hy = x + 74, g - 200
        if thing == 'jar': p.poly([(hx - 12, hy - 40), (hx + 12, hy - 40), (hx + 17, hy - 20), (hx + 6, hy + 4), (hx - 6, hy + 4), (hx - 17, hy - 20)], '#b9502c'); p.rect(hx - 9, hy - 48, hx + 9, hy - 40, gold); p.rect(hx - 16, hy - 26, hx + 16, hy - 20, '#2f6f86')
        if thing == 'lotus':
            p.line([(hx, hy + 10), (hx + 2, hy - 30)], '#3f7a4c', 5)
            for a in (-.8, -.4, 0, .4, .8): p.poly([(hx + 2, hy - 28), (hx + 2 + math.sin(a - .16) * 34, hy - 28 - math.cos(a - .16) * 34), (hx + 2 + math.sin(a) * 44, hy - 28 - math.cos(a) * 44), (hx + 2 + math.sin(a + .16) * 34, hy - 28 - math.cos(a + .16) * 34)], '#5aa7c0' if abs(a) != .4 else white)
        if thing == 'ankh': p.ring(hx, hy - 34, 13, gold, 7); p.line([(hx, hy - 20), (hx, hy + 14)], gold, 8); p.line([(hx - 15, hy - 12), (hx + 15, hy - 12)], gold, 8)
        if thing == 'staff': p.line([(hx, hy - 90), (hx, g)], '#7a4a26', 5); p.disc(hx, hy - 96, 11, gold)
    for i, q in enumerate([('#2f6f86', 'jar', 0), ('#3f7a4c', 'lotus', 1), ('#b9502c', 'ankh', 0), ('#2f6f86', 'staff', 0), ('#c88a2c', 'lotus', 1), ('#3f7a4c', 'jar', 0)]): man(58 + i * 128, *q)
    # the boat of the sun
    p.poly([(792, 372), (1018, 372), (1004, 352), (1016, 300), (1006, 298), (984, 392), (956, 412), (850, 412), (822, 392), (800, 298), (790, 300), (804, 352)], '#3f7a4c'); p.rect(832, 372, 982, 380, gold)
    p.disc(906, 250, 56, '#c8482a'); p.ring(906, 250, 60, gold, 7); [p.line([(906 + math.cos(a) * 68, 250 + math.sin(a) * 68), (906 + math.cos(a) * 88, 250 + math.sin(a) * 88)], gold, 5) for a in [i * math.pi / 8 for i in range(16)]]
    p.rect(864, 338, 948, 372, gold); p.rect(872, 346, 940, 372, '#b9502c')
    for k in range(8): p.line([(780 + k * 32, 432), (788 + k * 32, 424), (796 + k * 32, 432)], '#2f6f86', 4)
    for k in range(9): x = 30 + k * 128 if k < 6 else 0; c = ['#2f6f86', '#b9502c', '#3f7a4c'][k % 3]; (p.disc(x + 84, 78, 10, '#c8482a'), p.line([(x + 60, 98), (x + 108, 98)], c, 5), p.poly([(x + 74, 118), (x + 84, 104), (x + 94, 118)], c)) if k < 6 else None
    save(im, 'tombwall', wear=.2, blot=(206, 178, 128))
@art
def starceil():                          # the painted night sky of the kings
    im, p = new(512, 512, '#1c3a78')
    for j in range(8):
        for i in range(8): p.star(32 + i * 64, 32 + j * 64, 25, '#f2c04a', 5, .34, -math.pi / 2); p.disc(32 + i * 64, 32 + j * 64, 5, '#b9502c')
    save(im, 'starceil', wear=.22, blot=(120, 110, 104))
@art
def books():
    im, p = new(1024, 1024, '#2a1812'); R = random.Random(8); C = ['#7a2f2a', '#2f4a6a', '#3f5a3a', '#8a6a3a', '#5a3a5a', '#a88a5a', '#c9b48a', '#23404a', '#94482c', '#4a2f22', '#1f3a5c', '#6a1f2f']
    for r in range(4):
        y0, y1 = r * 256 + 26, r * 256 + 232; x = 6
        while x < 1016:
            w = min(R.choice((18, 22, 26, 30, 38)), 1018 - x); h = R.randint(130, 192); c = R.choice(C); lean = 0
            if w < 12: break
            if R.random() < .06: x += 22; continue
            a = np.array([int(c[k:k + 2], 16) for k in (1, 3, 5)]); hi = tuple(np.minimum(a * 1.35 + 12, 255).astype(int)); lo = tuple((a * .62).astype(int))
            p.rect(x, y1 - h, x + w - 2, y1, c); p.rect(x + 2, y1 - h + 2, x + 5, y1, hi); p.rect(x + w - 6, y1 - h, x + w - 2, y1, lo)
            g = R.choice(('#d9b04a', '#e8dcc0', '#caa25a'))
            for yy in (R.randint(12, 24), h - R.randint(18, 34)): p.rect(x + 2, y1 - h + yy, x + w - 3, y1 - h + yy + 4, g)
            if w > 24: p.rect(x + 6, y1 - h + 50, x + w - 7, y1 - h + 82, g if R.random() < .5 else lo)
            x += w
        p.rect(0, y1, 1024, y1 + 24, '#6b4426'); p.rect(0, y1, 1024, y1 + 5, '#94663a'); p.rect(0, y1 + 24, 1024, y1 + 34, '#1a0f0b')
    save(im, 'books', wear=.12)
@art
def stain():                             # a tall window of coloured glass
    im, p = new(512, 1024, '#171420'); R = random.Random(3); lead = '#171420'
    def pane(pts, c): p.poly(pts, c); p.line(pts + [pts[0]], lead, 5)
    J = ['#2f6fd0', '#1f4fa8', '#3f8fe0', '#2a5fc0', '#5aa8ec']; W = ['#e0402f', '#f0a02f', '#f8d24a', '#3fae6a', '#b05ad0', '#f07a4a']
    for j in range(16):
        for i in range(8): x, y = i * 64, j * 64; c = R.choice(J); pane([(x, y), (x + 64, y), (x + 64, y + 64), (x, y + 64)], c); 
    for cy, r in ((250, 200), (700, 200)):
        for k in range(16): a, b = k * math.pi / 8, (k + 1) * math.pi / 8; pane([(256 + math.cos(a) * 88, cy + math.sin(a) * 88), (256 + math.cos(a) * r, cy + math.sin(a) * r), (256 + math.cos(b) * r, cy + math.sin(b) * r), (256 + math.cos(b) * 88, cy + math.sin(b) * 88)], W[k % 2 * 2 + (k // 2) % 2])
        for k in range(8): a = k * math.pi / 4; pane([(256, cy), (256 + math.cos(a - .39) * 60, cy + math.sin(a - .39) * 60), (256 + math.cos(a) * 92, cy + math.sin(a) * 92), (256 + math.cos(a + .39) * 60, cy + math.sin(a + .39) * 60)], ['#f8e27a', '#f07a4a'][k % 2] if cy < 400 else ['#e8f4ff', '#7ad0e8'][k % 2])
        p.disc(256, cy, 26, lead); p.disc(256, cy, 21, '#fff2b8')
    for k in range(4): p.star(64 + k * 128, 476, 38, lead, 8, .55); p.star(64 + k * 128, 476, 32, W[(k * 2 + 1) % 6], 8, .55); p.star(64 + k * 128, 954, 38, lead, 8, .55); p.star(64 + k * 128, 954, 32, W[(k * 2) % 6], 8, .55)
    for x in (0, 248, 496): p.rect(x, 0, x + 16, 1024, '#0f0d16')
    for y in (0, 336, 672, 1008): p.rect(0, y, 512, y + 16, '#0f0d16')
    save(im, 'stain', wear=.10)
@art
def fresco():                            # looking up into the painted dome
    n = 1024; y, x = np.mgrid[0:n, 0:n]; dx, dy = (x - n / 2) / (n / 2), (y - n / 2) / (n / 2); r = np.hypot(dx, dy); a = np.arctan2(dy, dx)
    sky = np.array([54, 96, 168.]) * (r[..., None]) + np.array([244, 226, 168.]) * (1 - r[..., None]); c = noise(n, n, 180, 5, 5); m = np.clip((c - .50) * 6, 0, 1)[..., None] * np.clip((r - .22) * 4, 0, 1)[..., None]
    shade = .82 + .18 * np.clip((noise(n, n, 180, 5, 5) - .46) * 7, 0, 1)[..., None]; im = sky * (1 - m) + np.array([252, 238, 222.]) * shade * m
    im = Image.fromarray(np.clip(im, 0, 255).astype('uint8')).resize((n * S, n * S), Image.BICUBIC); p = Pen(ImageDraw.Draw(im)); g = '#e0b04c'
    for k in range(16):
        t = k * math.pi / 8; p.line([(512 + math.cos(t) * 150, 512 + math.sin(t) * 150), (512 + math.cos(t) * 512, 512 + math.sin(t) * 512)], '#b98a34', 9); p.line([(512 + math.cos(t) * 150, 512 + math.sin(t) * 150), (512 + math.cos(t) * 512, 512 + math.sin(t) * 512)], '#f2d080', 3)
        t += math.pi / 16
        for rr, s in ((250, 15), (345, 19), (440, 23)): p.star(512 + math.cos(t) * rr, 512 + math.sin(t) * rr, s, '#fff0b0', 8, .5, t)
    for rr, w in ((150, 12), (296, 5), (394, 5), (496, 16)): p.ring(512, 512, rr, '#9a6e24', w + 4); p.ring(512, 512, rr - 1, g, w)
    for k in range(24): t = k * math.pi / 12; p.poly([(512 + math.cos(t - .06) * 70, 512 + math.sin(t - .06) * 70), (512 + math.cos(t) * 138, 512 + math.sin(t) * 138), (512 + math.cos(t + .06) * 70, 512 + math.sin(t + .06) * 70)], '#fff2c0')
    p.disc(512, 512, 66, '#fffbe8'); p.ring(512, 512, 68, g, 6); save(im, 'fresco', wear=.10)
@art
def knot():                              # woven dragons cut into dark wood
    im, p = new(1024, 512, '#5a3620'); 
    for k in range(9): p.rect(0, k * 57, 1024, k * 57 + 2, '#43260f')
    def strand(ph, c, w, half):
        for i in range(64):
            if half is not None and (i // 4) % 2 != half: continue
            P = [(t * 1024 / 512, 256 + 118 * math.sin(t / 512 * math.pi * 2 * 4 + ph)) for t in range(i * 8, i * 8 + 10)]
            for dy in (0,): p.line([(x, y + dy) for x, y in P], c, w)
    for half in (None, 0, 1):
        for j, ph in enumerate((0, 2 * math.pi / 3, 4 * math.pi / 3)):
            if half is not None and j == 2 - half: continue
            strand(ph, '#2c170a', 46, half); strand(ph, '#a8713c', 34, half); strand(ph, '#c98f52', 22, half); strand(ph, '#7a4a22', 5, half)
    for y in (40, 446): p.rect(0, y, 1024, y + 26, '#2c170a'); p.rect(0, y + 4, 1024, y + 20, '#b57d44'); [p.disc(16 + i * 32, y + 12, 7, '#5a3620') for i in range(32)]
    save(im, 'knot', wear=.22)
@art
def reef():                              # the sea behind the great window
    n, h = 1024, 512; y, x = np.mgrid[0:h, 0:n]; v = (y / h)[..., None]; im = np.array([120, 232, 238.]) * (1 - v) + np.array([14, 72, 130.]) * v
    for k in range(7): cx = 90 + k * 150; w = 26 + 10 * (k % 3); d = np.exp(-(((x - cx - y * .28) / (w + y * .12)) ** 2)) * (1 - y / h) * 60; im += d[..., None]
    im = Image.fromarray(np.clip(im, 0, 255).astype('uint8')).resize((n * S, h * S), Image.BICUBIC); p = Pen(ImageDraw.Draw(im)); R = random.Random(12)
    for lay, (c, b) in enumerate((('#1f6f9c', 380), ('#17587f', 420), ('#0f4263', 462))):
        p.poly([(0, 512)] + [(i * 16, b + 26 * math.sin(i * .21 + lay * 2) + 14 * math.sin(i * .53 + lay)) for i in range(65)] + [(1024, 512)], c)
    C = ['#ff7f6a', '#ffb04a', '#e85a9a', '#b070e0', '#ffd86a', '#5ad0a0']
    for k in range(34):
        x0 = R.uniform(10, 1014); y0 = R.uniform(425, 505); c = R.choice(C); z = R.uniform(.6, 1.3) * (y0 - 330) / 130; t = R.randrange(3)
        if t == 0:
            for a in (-.9, -.5, -.15, .2, .55, .95): e = (x0 + math.sin(a) * 58 * z, y0 - math.cos(a) * 62 * z); p.line([(x0, y0), ((x0 + e[0]) / 2 - a * 4, (y0 + e[1]) / 2), e], c, 9 * z)
        elif t == 1: p.disc(x0, y0 - 14 * z, 32 * z, c, 24 * z); [p.line([(x0 - 24 * z + i * 9 * z, y0 - 20 * z), (x0 - 20 * z + i * 9 * z, y0 - 10 * z)], '#ffffff', 2) for i in range(5)]
        else: [p.line([(x0 + i * 9 * z, y0), (x0 + i * 9 * z + 7 * math.sin(i), y0 - 40 * z), (x0 + i * 9 * z - 6, y0 - 86 * z)], '#3fae7a', 5 * z) for i in range(5)]
    for k in range(30): x0, y0 = R.uniform(20, 1000), R.uniform(60, 370); c = R.choice(['#ffd24a', '#ff8a4a', '#ffffff', '#7ae0ff', '#ff6a8a']); s = R.uniform(.5, 1.2); d = R.choice((-1, 1)); p.disc(x0, y0, 16 * s, c, 9 * s); p.poly([(x0 - d * 12 * s, y0), (x0 - d * 26 * s, y0 - 9 * s), (x0 - d * 26 * s, y0 + 9 * s)], c); p.disc(x0 + d * 9 * s, y0 - 2 * s, 2 * s, '#102030')
    save(im, 'reef', wear=.05, q=86)
@art
def girih():                             # stars and crosses
    im, p = new(512, 512, '#1f6f86'); q = 256
    for j in range(-1, 3):
        for i in range(-1, 3):
            x, y = i * q, j * q
            p.star(x, y, 118, '#f4ead0', 8, .76); p.star(x, y, 108, '#17506e', 8, .76); p.star(x, y, 78, '#e0b04c', 8, .76); p.star(x, y, 68, '#2a9aa6', 8, .76); p.star(x, y, 40, '#f4ead0', 8, .76); p.star(x, y, 28, '#c8502f', 8, .5)
            X, Y = x + q / 2, y + q / 2; p.star(X, Y, 70, '#f4ead0', 4, .5, 0); p.star(X, Y, 56, '#c8502f', 4, .5, 0); p.star(X, Y, 28, '#e0b04c', 4, .6, 0)
    save(im, 'girih', wear=.12)
@art
def fret():                              # stepped spirals in red, blue and cream
    im, p = new(512, 512, '#a8402c')
    for r in range(2):
        for i in range(4):
            x, y = i * 128, r * 256; c = '#f0dcb0' if (i + r) % 2 == 0 else '#2f8a8a'
            for k in range(5): p.rect(x + k * 14, y + 214 - k * 34, x + 128 - 6, y + 214 - k * 34 + 34, c)
            p.rect(x + 40, y + 60, x + 122, y + 128, '#a8402c'); p.rect(x + 54, y + 74, x + 122, y + 128, c); p.rect(x + 66, y + 86, x + 112, y + 128, '#a8402c'); p.rect(x + 80, y + 100, x + 112, y + 114, c)
        p.rect(0, r * 256, 512, r * 256 + 10, '#e8b84a'); p.rect(0, r * 256 + 16, 512, r * 256 + 22, '#f0dcb0'); p.rect(0, r * 256 + 224, 512, r * 256 + 256, '#5a1f18')
        for i in range(16): p.disc(16 + i * 32, r * 256 + 240, 9, '#f0dcb0'); p.disc(16 + i * 32, r * 256 + 240, 4, '#2f8a8a')
    save(im, 'fret', wear=.24, blot=(150, 132, 104))
@art
def goldscreen():                        # a folding screen: cranes over the pines
    im, p = new(1024, 512, '#dcae4c')
    for j in range(5):
        for i in range(10): 
            if (i + j) % 2: p.rect(i * 103, j * 103, i * 103 + 103, j * 103 + 103, '#e6bc5c')
    p.disc(770, 128, 62, '#c8402f')
    for k, (y, c) in enumerate(((330, '#8fb0a0'), (380, '#4f8a80'), (432, '#255f66'))): p.poly([(0, 512)] + [(i * 16, y + 34 * math.sin(i * .13 + k * 1.7) - 16 * math.sin(i * .37 + k)) for i in range(65)] + [(1024, 512)], c)
    for bx, by, s in ((150, 420, 1.0), (930, 450, .8)):
        p.line([(bx, by + 60), (bx - 10 * s, by - 60 * s), (bx + 30 * s, by - 150 * s), (bx + 10 * s, by - 230 * s)], '#4a2c1c', 20 * s)
        for dx, dy, w in ((-60, -110, 74), (80, -160, 84), (-20, -230, 90), (60, -270, 60)): p.disc(bx + dx * s, by + dy * s, w * s, '#1f4f3a', 24 * s); p.disc(bx + dx * s, by + dy * s - 7 * s, w * .86 * s, '#3f7a4e', 15 * s)
    for cx, cy, s in ((420, 150, 1.0), (560, 236, .8), (330, 262, .65)):
        p.poly([(cx, cy), (cx - 90 * s, cy - 62 * s), (cx - 60 * s, cy - 8 * s), (cx - 20 * s, cy + 16 * s)], '#ffffff'); p.poly([(cx, cy), (cx + 60 * s, cy - 84 * s), (cx + 50 * s, cy - 16 * s), (cx + 14 * s, cy + 16 * s)], '#f2f2ee'); p.poly([(cx - 90 * s, cy - 62 * s), (cx - 60 * s, cy - 8 * s), (cx - 74 * s, cy - 14 * s)], '#1c1c22'); p.poly([(cx + 60 * s, cy - 84 * s), (cx + 50 * s, cy - 16 * s), (cx + 66 * s, cy - 34 * s)], '#1c1c22')
        p.disc(cx, cy + 6 * s, 34 * s, '#ffffff', 14 * s); p.line([(cx + 28 * s, cy + 2 * s), (cx + 66 * s, cy - 10 * s), (cx + 92 * s, cy - 6 * s)], '#ffffff', 8 * s); p.disc(cx + 92 * s, cy - 8 * s, 8 * s, '#c8402f'); p.line([(cx + 96 * s, cy - 6 * s), (cx + 118 * s, cy - 2 * s)], '#5a5a50', 4 * s); p.line([(cx - 30 * s, cy + 10 * s), (cx - 84 * s, cy + 22 * s)], '#3a3a3a', 4 * s)
    for x in range(0, 1025, 256): p.rect(x - 5, 0, x + 5, 512, '#2a1814')
    p.rect(0, 0, 1024, 10, '#2a1814'); p.rect(0, 502, 1024, 512, '#2a1814'); save(im, 'goldscreen', wear=.10)
@art
def damask():                            # wall paper: any colour can be laid over it
    im, p = new(512, 512, '#efefef')
    for j in range(3):
        for i in range(3):
            for ox, oy in ((0, 0), (128, 128)):
                x, y = i * 256 + ox, j * 256 + oy
                for a in range(8): t = a * math.pi / 4; p.poly([(x, y), (x + math.cos(t - .3) * 46, y + math.sin(t - .3) * 58), (x + math.cos(t) * 76, y + math.sin(t) * 96), (x + math.cos(t + .3) * 46, y + math.sin(t + .3) * 58)], '#ffffff' if a % 2 == 0 else '#fafafa')
                p.disc(x, y, 20, '#dadada'); p.disc(x, y, 11, '#ffffff'); [p.disc(x + math.cos(t) * 30, y + math.sin(t) * 36, 5, '#dadada') for t in [k * math.pi / 4 for k in range(8)]]
    save(im, 'damask', wear=.05)
@art
def panel():                             # wooden panels, any wood
    im, p = new(512, 512, '#e4e4e4'); r = noise(512, 512, 64, 3)
    for i in range(2):
        x = i * 256
        for q, c in ((14, '#a8a8a8'), (18, '#ffffff'), (30, '#bcbcbc'), (36, '#f0f0f0'), (62, '#ffffff'), (68, '#e6e6e6')): p.rect(x + q, q, x + 256 - q + (4 if q == 14 else 0), 512 - q + (4 if q == 14 else 0), c)
    for k in range(90): x = (k * 97) % 512; p.line([(x, 0), (x + 5 * math.sin(k), 256), (x, 512)], '#d4d4d4' if k % 2 else '#eaeaea', 1.2)
    save(im, 'panel', wear=.16)
@art
def rings():                             # a cut trunk: every ring is a year
    n = 1024; y, x = np.mgrid[0:n, 0:n]; r = np.hypot(x - n / 2, y - n / 2); a = np.arctan2(y - n / 2, x - n / 2); w = r + 16 * noise(n, n, 256, 2) * 2 + 7 * np.sin(a * 5) + 4 * np.sin(a * 11 + 1)
    v = .5 + .5 * np.sin(w * .30 + 2.5 * np.sin(w * .021)); v = v ** 1.6; c = np.array([120, 76, 42.]) * (1 - v[..., None]) + np.array([206, 154, 96.]) * v[..., None]; c *= (.82 + .3 * noise(n, n, 40, 7))[..., None]
    for k in range(9): t = k * .71 + .3; d = np.abs(np.sin(a - t)) * r; c = np.where(((d < 2.2) & (np.cos(a - t) > 0) & (r > 40 + 30 * (k % 4)))[..., None], c * .5, c)
    Image.fromarray(np.clip(c, 0, 255).astype('uint8')).save(OUT + '/rings.jpg', quality=84); print('rings')
@art
def seagold():                           # small sea-blue and gold stones for floors
    im, p = new(512, 512, '#e8dcc0'); R = random.Random(2)
    for j in range(16):
        for i in range(16):
            d = abs(i % 8 - 3.5) + abs(j % 8 - 3.5); c = '#2f8f9c' if d < 2 else ('#f2e6cc' if d < 4 else ('#5ab4b8' if d < 5 else '#e0a85a')); a = np.array([int(c[k:k + 2], 16) for k in (1, 3, 5)]) * R.uniform(.88, 1.08); p.round(i * 32 + 2, j * 32 + 2, i * 32 + 30, j * 32 + 30, 4, tuple(np.clip(a, 0, 255).astype(int)))
    save(im, 'seagold', wear=.10)
@art
def water():                             # light playing on a pool
    n = 512; y, x = np.mgrid[0:n, 0:n] / n; rng = np.random.default_rng(6); pts = rng.random((46, 2)); d = np.full((n, n, 2), 9.)
    for px, py in pts:
        dx = np.abs(x - px); dy = np.abs(y - py); e = np.hypot(np.minimum(dx, 1 - dx), np.minimum(dy, 1 - dy)); far = np.maximum(e, d[..., 0]); d[..., 0] = np.minimum(d[..., 0], e); d[..., 1] = np.minimum(d[..., 1], np.where(far == d[..., 0], 9, far))
    k = np.clip(1 - (d[..., 1] - d[..., 0]) * 22, 0, 1) ** 1.6; b = noise(n, n, 128, 3); c = np.array([32, 132, 158.]) * (.8 + .4 * b[..., None]) * (1 - k[..., None]) + np.array([176, 240, 240.]) * k[..., None]
    Image.fromarray(np.clip(c, 0, 255).astype('uint8')).save(OUT + '/water.jpg', quality=84); print('water')
for k, f in ART.items():
    if not ONLY or k in ONLY: f()
