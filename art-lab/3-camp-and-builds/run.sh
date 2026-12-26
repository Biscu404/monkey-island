# run.sh asset [state-suffix...] : draw <asset>.lua then make the contact sheet
a=$1
D:/aseprite/build/bin/aseprite.exe -b --script $a.lua || exit 1
python sheet.py $a $(for n in 1 2 3 4 5 6; do echo ${a}_$n.png; done)
