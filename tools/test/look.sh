cd /home/claude/MidnightSouvenirs; rm -f /home/claude/test/$2[0-9]*.jpg; timeout 500 xvfb-run -a -s '-screen 0 1280x720x24' /root/engine/godot --path . --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 -s /home/claude/test/look.gd -- "$@" 2>&1 | grep -E "SCRIPT|SHADER|rror|gd:|\[[0-9]\]" | grep -v "vsync\|cpu-note\|V-Sync" | head -20; cd /home/claude/test; python3 - "$2" <<'P'
import cv2,glob,sys,numpy as np
f=[cv2.resize(cv2.imread(p),(960,540),interpolation=cv2.INTER_AREA) for p in sorted(glob.glob(sys.argv[1]+'[0-9]*.jpg'),key=lambda s:int(''.join(c for c in s if c.isdigit())))]
if len(f)%2: f.append(f[0]*0)
cv2.imwrite(sys.argv[1]+'.jpg',np.vstack([np.hstack(f[k:k+2]) for k in range(0,len(f),2)]),[1,86])
P
