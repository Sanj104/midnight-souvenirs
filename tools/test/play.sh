#!/bin/bash
cd /home/claude/tcopy; timeout ${3:-580} /root/engine/godot --headless --path . --fixed-fps 60 -s /home/claude/test/play.gd -- $1 ${2:-0.6} $5 2>&1 | grep --line-buffered -vE "^$|Godot Engine|leaked|RID|resources still|object.cpp|resource.cpp"
