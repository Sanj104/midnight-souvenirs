#!/bin/bash
# place tod views prefix [night] ; makes /home/claude/test/<prefix>.jpg sheet
cd /home/claude/MidnightSouvenirs; rm -f /home/claude/test/$4[0-9]*.jpg
timeout 400 xvfb-run -a -s "-screen 0 1280x720x24" /root/engine/godot --path . --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 30 -s /home/claude/test/shots.gd -- "$1" "$2" "$3" "$4" "${5:-day}" "${6:-mira}" 2>&1 | grep -E "load ms|draws|SCRIPT|ERROR: .*res|rror:|at: .*res://" | grep -v leaked | head -14
cd /home/claude/test; python3 - "$4" <<'P'
import cv2,glob,sys,numpy as np
f=sorted(glob.glob(sys.argv[1]+'[0-9]*.jpg'),key=lambda s:int(''.join(c for c in s if c.isdigit())[-1:])); r=[cv2.resize(cv2.imread(p),(960,540),interpolation=cv2.INTER_AREA) for p in f]
while len(r)%2: r.append(r[0]*0)
cv2.imwrite(sys.argv[1]+'.jpg',np.vstack([np.hstack(r[k:k+2]) for k in range(0,len(r),2)]),[1,88])
P
