cd /home/claude/MidnightSouvenirs; [ -n "$IMP" ] && timeout 400 /root/engine/godot --headless --path . --import >/dev/null 2>&1
timeout 120 xvfb-run -a -s '-screen 0 1280x720x24' /root/engine/godot --path . --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 30 --resolution 1280x720 -s /home/claude/test/line.gd -- "$@" 2>&1 | grep -A3 "SCRIPT\|SHADER\|Parse" | head -20
