#!/bin/bash
# shoot.sh PREFIX "name:x,y;..." [zoom]
export HOME=/tmp/w/home SPOTS="$2" ZOOM="$3"; cd /home/user/monkey-island
timeout 280 xvfb-run -a -s "-screen 0 1280x720x24" /tmp/w/gd/Godot_v4.8-stable_linux.x86_64 --path . --rendering-driver opengl3 --resolution 1280x720 -- --solo --island sector1 --name Mock --shot "$1" > "$1log" 2>&1; grep -E "SCRIPT ERROR|shots done|Parse" -A2 "$1log" | head
