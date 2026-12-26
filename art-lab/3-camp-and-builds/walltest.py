import sys
from PIL import Image
a=sys.argv[1]; S=4
out=Image.new('RGB',(3*170*S,2*96*S),(103,125,70))
for n in range(1,7):
    t=Image.open('%s_%d.png'%(a,n)).convert('RGBA')
    c=Image.new('RGBA',(170,96),(103,125,70,255))
    # L corner: a run going back from the left end, then five in a row
    for k in (2,1): c.alpha_composite(t,(8,56-24*k))
    for k in range(5): c.alpha_composite(t,(8+24*k,56))
    c.alpha_composite(t,(140,20))
    i=(n-1)%3; j=(n-1)//3
    out.paste(c.resize((170*S,96*S),0),(i*170*S,j*96*S))
out.save('sheet_%s.png'%a)
