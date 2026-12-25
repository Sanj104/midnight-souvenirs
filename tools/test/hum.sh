cd /home/claude/MidnightSouvenirs; timeout 400 /root/engine/godot --headless --path . --import 2>&1 | grep -iE "error" | head -3; timeout 200 xvfb-run -a -s '-screen 0 1280x720x24' /root/engine/godot --path . --rendering-driver opengl3 --audio-driver Dummy -s /home/claude/test/hum.gd -- "$1" "$2" 2>&1 | grep -E "SCRIPT|Error|gd:" | head; cd /home/claude/test; python3 -c "
import cv2,numpy as np
cv2.imwrite('h.jpg',np.vstack([cv2.imread('h%d.jpg'%i) for i in range(3)]))"
