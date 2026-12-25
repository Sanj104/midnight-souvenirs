#!/bin/bash
cd /home/claude/MidnightSouvenirs; for p in $@; do timeout 100 xvfb-run -a -s "-screen 0 1280x720x24" /root/engine/godot --path . --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 30 -s /home/claude/test/boss.gd -- $p n_$p 2>&1 | grep -A3 "SCRIPT" | head -5; done
