exec(open('sheet.py').read().split("lineup('test")[0])
out=Image.new('RGBA',(5*30*10,2*30*10),(174,148,104,255))
for r,n in enumerate((1,3)):
    for k,i in enumerate((2,3,4,8,9)):
        out.alpha_composite(frame(n,i,axe=True).crop((9,17,39,47)).resize((300,300),0),(k*300,r*300))
out.save('test_walk.png')
