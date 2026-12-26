exec(open('sheet.py').read().split("lineup('test")[0])
out=Image.new('RGBA',(4*30*12,2*30*12),(174,148,104,255))
for n in range(8):
    out.alpha_composite(frame(n+1,0).crop((9,16,39,46)).resize((360,360),0),((n%4)*360,(n//4)*360))
out.save('test_zoom.png')
