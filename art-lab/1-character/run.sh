"D:/aseprite/build/bin/aseprite.exe" -b --script-param dir="D:/Monkey Island/art-lab/1-character" --script build.lua 2>&1 | head -5
python sheet.py && python zoom.py
