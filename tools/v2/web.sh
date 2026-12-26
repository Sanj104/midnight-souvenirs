#!/bin/bash
# Builds the browser version into a folder: web.sh <godot program> <web template zip> <output folder>
# The page loads the game in 24 MB parts, because GitHub does not take files over 100 MB.
set -e
GODOT="$1"; TPL="$2"; OUT="$3"; HERE="$(cd "$(dirname "$0")/.." && pwd)"; TMP="$OUT.tmp"
rm -rf "$TMP"; mkdir -p "$TMP/web" "$OUT"
sed "s#^html/export_icon=false#custom_template/release=\"$TPL\"\nhtml/export_icon=false#" "$HERE/export_presets.cfg" > "$HERE/../game/export_presets.cfg"
trap 'rm -f "$HERE/../game/export_presets.cfg"' EXIT
"$GODOT" --headless --path "$HERE/../game" --export-release "Web" "$(cygpath -m "$TMP/web/index.html" 2>/dev/null || echo "$TMP/web/index.html")" 2>&1 | grep -iE "^(SCRIPT )?ERROR" | head -5 || true
rm -f "$OUT"/game.part* "$OUT"/index.*
cp "$TMP"/web/index.js "$TMP"/web/index.wasm "$TMP"/web/index.audio*.js "$OUT/"; cp "$HERE/../game/icon.png" "$OUT/"; cp "$HERE/../game/art2d/menu_day.jpg" "$OUT/cover.jpg"; cp "$HERE/manifest.webmanifest" "$HERE/programs.json" "$OUT/"
split -b 24m -d -a 2 "$TMP/web/index.pck" "$OUT/game.part"
cd "$OUT"; python - "$HERE/shell.html" "$TMP/web/index.pck" <<'P'
import glob,os,json,hashlib,sys
from PIL import Image
im=Image.open('icon.png'); [im.resize((n,n),Image.LANCZOS).save('icon-%d.png'%n) for n in(192,512)]
p=sorted(glob.glob('game.part*')); T=sum(os.path.getsize(x) for x in p+['index.wasm']); h=hashlib.sha1(open(sys.argv[2],'rb').read()); h.update(open(sys.argv[1],'rb').read()); v=h.hexdigest()[:10]
s=open(sys.argv[1],encoding='utf8').read().replace('PARTLIST',json.dumps(p)).replace('TOTALSIZE',str(T)).replace('VERSION',v); open('index.html','w',encoding='utf8',newline='\n').write(s); print(p,round(T/1e6,1),'MB',v)
P
rm -rf "$TMP"
