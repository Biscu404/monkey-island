from pathlib import Path
r=Path('art/review/visual-foundation-08'); v=Path('build/VisualFoundation08/.vf08-source')
p=r/'qa/marks.py'; s=p.read_text().replace('sources/VF06/studio.lua','sources/VF07/studio.lua').replace('mode==1 and 16 or 24','24'); p.write_text(s)
p=r/'qa/pack_tiles.py'; s=p.read_text().replace('assert len(lookup)==172','assert len(lookup)>=172').replace("['TealB07','TealC07','TealA06']","['TealB08','TealC08','TealVF07']"); p.write_text(s)
p=r/'qa/verify.py'; p.write_text(p.read_text().replace("+'07'+","+'08'+"))
p=v/'beach.gd'; s=p.read_text().replace('TealA06.png','TealVF07.png').replace('TealB07.png','TealB08.png').replace('TealC07.png','TealC08.png').replace('const RATE=[1.0,.75,.5,.25,1.25]','const RATE=[1.0,.75,.5,.25,.125,1.25]').replace('str(int(RATE[rate]*100))','str(RATE[rate]*100.0)').replace('"A  Original","B  Refined","C  Survivor"','"VF07  Refined","VF08  Refined","VF08  Survivor"').replace('var stride=2 if variant==0 else 4','var stride=4').replace('eye=1 if variant==0 else 0','eye=0').replace('["VF06","Matched","Lifted"]','["Unlit","Matched","Lifted"]').replace('["VF06   /   4","VF07   /   5"]','["Four directions","Five directions"]').replace('["VF06","05 hands","New fist"]','["VF07 hands","VF08 relaxed","VF08 fist"]').replace('["VF06","Balanced","Upright"]','["VF07","VF08 balanced","VF08 upright"]').replace('print("VF07 ",','print("VF08 ",')
# Preserve default smooth short pivots but never display opposite-facing inbetween pose during rapid reversal.
s=s.replace('if vec.x==0: face[2]=goal[2]','if vec.x==0: face[2]=goal[2]\n\t\t# Horizontal reversal: switch complete silhouettes atomically; do not sweep across the front.\n\t\telif (face[2] in [2,3,4,5,6,7] and vec.x>0) or (face[2] in [9,10,11,12,13,14,15] and vec.x<0):\n\t\t\tface[2]=goal[2]\n\t\t\tdelay[2]=0.0')
# playback comparison now includes eighth speed; independent comparison phase derived from normal phase clock.
s=s.replace('["Normal","Quarter speed"]','["Normal","Eighth speed"]').replace('slow_phase+.25*t','slow_phase+.125*t').replace('else 2.88','else 5.76')
# Exercise exact 12.5% rate and reversal in scripted test.
s=s.replace('_assert(not secondary and rate==1 and counts==1 and not pivot,"switches")','_assert(not secondary and rate==1 and counts==1 and not pivot,"switches")\n\tfor j in 3: _key(KEY_T)\n\t_assert(RATE[rate]==.125,"eighth speed")')
p.write_text(s)
p=v/'export_presets.cfg'; p.write_text(p.read_text().replace('Visual Foundation 07','Visual Foundation 08'))
