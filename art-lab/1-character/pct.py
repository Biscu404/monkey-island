from PIL import Image
for n in range(1,9):
    b=Image.open(f'survivor_{n}.png').convert('RGBA'); s=Image.open(f'survivor_{n}_shirt.png').convert('RGBA'); a=b.copy(); a.alpha_composite(s)
    op=sum(1 for x in range(48) for y in range(48) if a.getpixel((x,y))[3] and a.getpixel((x,y))!=(30,24,30,255))
    sh=sum(1 for x in range(48) for y in range(48) if s.getpixel((x,y))[3])
    print(n,round(100*sh/op),end='; ')
