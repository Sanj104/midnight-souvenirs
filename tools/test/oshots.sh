cd /home/claude/MidnightSouvenirs; rm -f /home/claude/test/o_*
(timeout ${1:-300} xvfb-run -a -s "-screen 0 1280x720x24" /root/engine/godot --path . --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 30 -s /home/claude/test/o1.gd > /home/claude/test/lo.txt 2>&1) &
P=$!; while kill -0 $P 2>/dev/null; do sleep 2; if grep -qE "SCRIPT ERROR|SHADER ERROR" /home/claude/test/lo.txt; then sleep 2; pkill -f o1.gd; break; fi; done
grep -E -A5 "SCRIPT|SHADER|load ms|draw" /home/claude/test/lo.txt | head -30
cd /home/claude/test; ls o_* 2>/dev/null | wc -l; ffmpeg -y -v error -pattern_type glob -i 'o_*.jpg' -vf "scale=960:-1,tile=2x5" -frames:v 1 oo.jpg
