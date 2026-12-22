#!/usr/bin/env python3
"""Rebuilds the whole art kit: paints the pieces, imports them, builds the TileSet.

    python tools/build_art_kit.py

Same as running gen_art_kit.py, then `godot --import`, then tools/build_kit_tileset.gd.
"""
import os, subprocess, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from check import find_godot, ROOT

subprocess.run([sys.executable, os.path.join(ROOT, "tools", "gen_art_kit.py")], check=True)
g = find_godot()
subprocess.run([g, "--headless", "--path", ROOT, "--import"], check=True, capture_output=True)
subprocess.run([g, "--headless", "--path", ROOT, "-s", "res://tools/build_kit_tileset.gd"], check=True)
