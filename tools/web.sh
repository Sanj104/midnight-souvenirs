#!/bin/bash
# builds the browser version into exp/site: the full pack for laptops, a small pack for phones and tablets
set -e; cd /home/claude/exp; rm -rf winw web site; mkdir -p web site; cp -a /home/claude/MidnightSouvenirs winw; cp export_presets.cfg winw/; cd winw
ex(){ /root/engine/godot --headless --path . --export-release "Web" ../web/$1.html 2>&1 | grep -iE "error" | head -5 || true; }
ex index
cd ..; cp web/index.js web/index.wasm web/index.audio*.js site/; cp winw/icon.png winw/README.txt site/; cp /home/claude/MidnightSouvenirs/art2d/menu_day.jpg site/cover.jpg
python3 light.py winw; cd winw; /root/engine/godot --headless --path . --import 2>&1 | grep -iE "error" | head -5 || true; ex phone; cd ..
split -b 24m -d -a 2 web/index.pck site/game.part; split -b 24m -d -a 2 web/phone.pck site/phone.part; [ -f programs.json ] || echo "{\"l\":[],\"p\":[]}" > programs.json; cp programs.json sw.js manifest.webmanifest icon-192.png icon-512.png site/; touch site/.nojekyll
python3 - <<'P'
import glob,os,json,hashlib
S=[]; H=lambda f:hashlib.sha1(open(f,'rb').read()).hexdigest()[:10]
for a,b in (('game','index'),('phone','phone')):
    p=sorted(os.path.basename(x) for x in glob.glob('site/%s.part*'%a)); T=sum(os.path.getsize('site/'+x) for x in p+['index.wasm']); S.append([p,T,H('web/%s.pck'%b)]); print(a,len(p),T/1e6,S[-1][2])
s=open('shell.html').read().replace('PARTSETS',json.dumps(S)).replace('VERSION',H('web/index.wasm')); open('site/index.html','w').write(s)
P
