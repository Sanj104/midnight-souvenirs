import sys; sys.path.insert(0,'/home/claude/art'); from lib import *
from PIL import Image,ImageDraw,ImageFont
W,H=900,1010; f=lambda n,s:ImageFont.truetype(n,s)
import subprocess; 
from fontTools.ttLib import TTFont
t=TTFont('/home/claude/MidnightSouvenirs/assets/cinzel.woff2'); t.flavor=None; t.save('/tmp/cinzel.ttf')
im=Image.new('L',(W,H),0); d=ImageDraw.Draw(im)
for k,w in((36,7),(54,3)): d.rounded_rectangle((k,k,W-k,H-k),30,outline=255,width=w)
def c(s,y,z): q=f('/tmp/cinzel.ttf',z); d.text((W/2,y),s,255,font=q,anchor='mm')
c('MIDNIGHT',690,104); c('SOUVENIRS',790,92); c('A TRAVEL DIARY',890,44)
cx,cy=W/2,360
for r,w in((225,7),(205,3),(120,3)): d.ellipse((cx-r,cy-r,cx+r,cy+r),outline=255,width=w)
for k in range(16):
    a=k*np.pi/8; r=200 if k%4==0 else (150 if k%2==0 else 112); p=[(cx+np.sin(a)*r,cy-np.cos(a)*r)]+[(cx+np.sin(a+s)*36,cy-np.cos(a+s)*36) for s in(.39,-.39)]; d.polygon(p,outline=255,fill=255 if k%2==0 else 0)
d.ellipse((cx-46,cy-46,cx+46,cy+46),fill=0,outline=255,width=5); d.ellipse((cx-30,cy-34,cx+34,cy+30),fill=255); d.ellipse((cx-12,cy-42,cx+44,cy+14),fill=0)
im.save('/home/claude/gen/gold.png')
