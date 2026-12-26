python src/draw.py && python src/sheet.py check/s1.png 6 $(python -c "
import sys;sys.path.insert(0,'src');import draw;print(' '.join(draw.ALL))")
