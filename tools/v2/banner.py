"""The wide picture for the store page, 1024 x 500, from an in-game photo and a portrait with a clear background:
   banner.py photo.jpg portrait.png game_folder out.png"""
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont
photo, who, G, out = sys.argv[1:5]
W, H = 1024, 500
im = Image.open(photo).convert('RGB'); k = W / im.width; im = im.resize((W, round(im.height * k)), Image.LANCZOS); y = min(max(0, im.height - H), 40); im = im.crop((0, y, W, y + H)).convert('RGBA')
shade = Image.new('L', (W, 1)); shade.putdata([int(170 * max(0, min(1, 1.25 - x / W * 1.35))) for x in range(W)]); dark = Image.new('RGBA', (W, H), (14, 14, 52, 255)); dark.putalpha(shade.resize((W, H))); im.alpha_composite(dark)
p = Image.open(who).convert('RGBA'); p = p.crop(p.getbbox()); k = 470 / p.height; p = p.resize((round(p.width * k), 470), Image.LANCZOS); at = (700 - p.width // 2, H - 462)
m = Image.new('L', (W, H)); m.paste(p.split()[3], at); soft = Image.new('RGBA', (W, H), (12, 12, 44, 255)); soft.putalpha(m.filter(ImageFilter.GaussianBlur(16)).point(lambda v: int(v * .7))); im.alpha_composite(soft); im.paste(p, at, p)
def text(at, s, size, col):
    f = ImageFont.truetype(G + '/assets/cinzel.woff2', size); l = Image.new('RGBA', (W, H)); ImageDraw.Draw(l).text((at[0] + 2, at[1] + 4), s, font=f, fill=(0, 0, 20, 230)); im.alpha_composite(l.filter(ImageFilter.GaussianBlur(5))); ImageDraw.Draw(im).text(at, s, font=f, fill=col)
text((52, 128), 'Midnight', 84, (255, 232, 170)); text((52, 216), 'Souvenirs', 84, (255, 232, 170)); text((56, 330), 'Collect by Day.', 30, (255, 250, 235)); text((56, 370), 'Survive by Night.', 30, (190, 210, 255))
im.convert('RGB').save(out)
