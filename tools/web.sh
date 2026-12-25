#!/bin/bash
# builds the browser version into exp/site
set -e; cd /home/claude/exp; rm -rf winw web site; mkdir -p web site; cp -a /home/claude/MidnightSouvenirs winw; cp export_presets.cfg winw/; cd winw
/root/engine/godot --headless --path . --export-release "Web" ../web/index.html 2>&1 | grep -iE "error" | head -5 || true
cd ..; cp web/index.js web/index.wasm web/index.audio*.js site/; cp winw/icon.png winw/README.txt site/; cp /home/claude/MidnightSouvenirs/art2d/menu_day.jpg site/cover.jpg; split -b 24m -d -a 2 web/index.pck site/game.part; touch site/.nojekyll
python3 - <<'P'
import glob,os,json,hashlib
p=sorted(os.path.basename(x) for x in glob.glob('site/game.part*')); T=sum(os.path.getsize('site/'+x) for x in p+['index.wasm']); v=hashlib.sha1(open('web/index.pck','rb').read()).hexdigest()[:10]
s=open('shell.html').read().replace('PARTLIST',json.dumps(p)).replace('TOTALSIZE',str(T)).replace('VERSION',v); open('site/index.html','w').write(s); print(p,T,v)
P
