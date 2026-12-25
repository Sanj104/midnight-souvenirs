cd /home/claude/MidnightSouvenirs; G="xvfb-run -a -s '-screen 0 1280x720x24' /root/engine/godot --path . --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 30"
eval "timeout 900 $G -s /home/claude/test/air.gd -- $1 768" 2>&1 | grep -E "SCRIPT|gd:|^[a-z]+$"
while read p v; do case ",$1," in *,$p,*) eval "timeout 200 $G -s /home/claude/test/photo.gd -- $p $v" 2>&1 | grep -A3 "SCRIPT" | head -5;; esac; done <<'X'
norway -60,13,10,26,6,36
brazil 108,18,54,-30,2,36
egypt -150,18,-100,60,-2,66
baghdad 0,16,-134,24,4,54
florence 0,18,-112,-26,8,54
mexico 0,18,-140,26,2,60
japan 0,44,-150,26,-6,50
london 50,24,-46,30,-12,46
home 0,17,-56,20,2,34
maldives 70,6,268,-20,6,-52
X
echo ENDED
