cd /home/claude/MidnightSouvenirs; G=/root/engine/godot
timeout 40 $G --headless --path . -s /home/claude/test/chk.gd 2>&1 | grep -A1 -E "SCRIPT ERROR|BAD" | head -20 > /tmp/c.txt; if [ -s /tmp/c.txt ]; then cat /tmp/c.txt; exit 0; fi
rm -f /home/claude/test/w_*; (time timeout ${1:-200} xvfb-run -a -s "-screen 0 1280x720x24" $G --path . --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 30 -s /home/claude/test/w1.gd > /home/claude/test/lw.txt 2>&1) 2>&1 | grep real; grep -E -A4 "SCRIPT|SHADER|ERROR" /home/claude/test/lw.txt | grep -v "still in use" | head -40
cd /home/claude/test; ls w_*.jpg | wc -l; ffmpeg -y -v error -pattern_type glob -i 'w_*.jpg' -vf "scale=960:-1,tile=2x5" -frames:v 1 ww.jpg
