from PIL import Image
o=Image.new('RGB',(1500,1560)); y=0
for r in (['red_moss_a','red_moss_b','red_moss_c'],['daisy_a','daisy_b','daisy_c'],['cactus_a','cactus_b','cactus_c'],['lich_a','lich_b','juniper']):
    for n,k in enumerate(r): o.paste(Image.open(f'page/{k}.png').resize((500,321)),(n*500,y))
    y+=321
o.paste(Image.open('page/set.png'),(0,y)); o.save('check/opts.png')
