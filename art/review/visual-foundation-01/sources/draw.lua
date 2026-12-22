-- Visual Foundation 01 | original pixel studies. Run in Aseprite batch mode.
-- The two resolutions are independently placed pixels. Feet meet (20,40).
local root=app.params.root
local C={k="24202a",h="392a2e",m="564044",v="8b5841",d="874737",s="bc6742",a="e59558",l="ffc47b",
  w="ffdb94",b="513230",o="8c5030",g="d18b43",y="ffc868",p="272634",n="3c3b4a",j="585560",i="777077",u="ebcda2"}
local shirts={{"173337","195055","237378","439591","8cc8ac"},{"592833","8e3831","be502f","ea7841","ffaf5e"}}
local function rgb(hex)
  return Color{r=tonumber(hex:sub(1,2),16),g=tonumber(hex:sub(3,4),16),b=tonumber(hex:sub(5),16)}
end
local small={
  { -- boots, rolled trousers
   2,15,".knnnpnnnp",".kjjnkpnnp",".knnnkpnnp","kjjnpp.pnp","kjjnp..pnp",".knnp..dap",".dsa...sdb",".asb...bob",".bok...boob",".boob..kkkk",".kkkk"},
  { -- shirt
   1,6,"...2sd1g","..431asb21",".43221sgo11","432221go211","32122go2210","2112go22210",".012g11210","..1g112210","..g1112210",".oo2210110",".b0110.10"},
  { -- head
   3,0,"..mhhk",".mhmhmhk","khhhkhhk","khskaall",".hasakak",".kdsaaas","..dshadh","...dkhh"},
  { -- bag and strap
   1,7,".......g",".......go",".......g","......go",".....go","....go","...go","..go",".ygob",".gogb",".oob",".bb"},
  { -- idle arms
   0,9,".43.......11",".32.......11","431.......12","342.......32","as........sd","as........as","as........as","ls........sd","sd.........b",".b"},
  { -- raised arms
   0,9,".43.......11",".32.......11","431.......42",".442......sa",".las.......sas","..aal......dsd","...saaalsala","....dssssdss"}
}
local large={
  {2,19,".knnnppnnnp",".kjjjnnnnnp",".kjjnpknnnp","kjjjnk.pnnp","kjjnnk.pnnp","knnnp..pnnp",".knnp..psdb",".dsab..dasb",".lab...bsbb",".sob...boob",".boob..bgoob",".bgoob.kkkkk",".kkkkk"},
  {1,8,"....2ssd1go","...43dsasbo1","..43321la1go1",".4333221sg021",".3322221go211",".212222go2210",".20122go22210","..012go122210","...1go1112210","...go12222210","..go122122210",".bo2221011110","..01110.110"},
  {3,0,"....mhk","..mmhmhhk",".vmhhhmmhk","khhmhhkhhk",".khskalaak",".kahsakaka",".kdsaaaals","..kdsahddh","...dskhhh","....dbkk"},
  {1,9,".........go",".........go","........go",".......go","......go",".....go","....go","...go","..go",".byygo",".gooyb",".ogggb",".boob","..bb"},
  {0,11,"..43........11",".432........11",".332........21",".321........32","4431........43",".lad........as",".as.........as",".as.........ad",".la.........as",".as.........sd",".sd..........b","..b"},
  {0,11,"..43........11",".432........11",".332........21",".321........32","4431........43",".lad........asla","..laa........sasd","...sal.......bdb","....saaalaalsa",".....dsssssasb","...........db"}
}
local function paint(H,t)
  local S=Sprite(64,48,ColorMode.RGB)
  local layers={S.layers[1]}
  for i,name in ipairs({"Trousers and boots","Shirt","Head","Leather satchel","Bamboo rod","Sleeves and hands"}) do
    if i>1 then layers[i]=S:newLayer() end
    layers[i].name=name
  end
  local pal=Palette(1+#shirts*5+18)
  local q=1
  for c in ("khmvdsalwbogypnjiu"):gmatch(".") do pal:setColor(q,rgb(C[c])) q=q+1 end
  for _,set in ipairs(shirts) do for _,hex in ipairs(set) do pal:setColor(q,rgb(hex)) q=q+1 end end
  S:setPalette(pal)
  local left=H==26 and 14 or 13
  for f=1,4 do
    if f>1 then S:newEmptyFrame() end
    local second=f>2
    local fish=f%2==0
    for i,hex in ipairs(shirts[second and 2 or 1]) do C[tostring(i-1)]=hex end
    local function draw(index,shape)
      local img=Image(64,48,ColorMode.RGB)
      local function put(x,y,key)
        img:drawPixel(left+x,40-H+y,rgb(assert(C[key],key)))
      end
      if shape then
        for r=3,#shape do
          local row=shape[r]
          for col=1,#row do
            local c=row:sub(col,col)
            if c~="." then put(shape[1]+col-1,shape[2]+r-3,c) end
          end
        end
      end
      if index==3 and second then
        local x=3
        for j,r in ipairs({"..mgk",".mhhk","mhhk","hhk.","hk..","k..."}) do
          for i=1,#r do local ch=r:sub(i,i) if ch~="." then put(x+i-4,j,ch) end end
        end
        if H==26 then put(7,6,"a") put(8,6,"s") put(8,7,"d") put(9,7,"s") put(8,6,"a") put(9,6,"d")
        else put(8,7,"a") put(9,7,"a") put(8,8,"s") put(9,8,"s") put(10,8,"a") put(11,8,"s") put(10,7,"s") put(11,7,"d") put(9,9,"d") end
      end
      if index==5 then
        local x0,y0=H==26 and 10 or 12,H==26 and 15 or 19
        local last=H==26 and 22 or 26
        for n=-3,last do
          local x=x0+math.floor(n*0.68+0.5)
          local y=y0-n
          put(x,y,n%6==0 and "k" or "b")
          if n<last-2 then put(x-1,y,n%6==0 and "o" or (n>0 and "y" or "g")) end
        end
        put(x0-2,y0+2,"p") put(x0-1,y0+2,"i") put(x0-2,y0+3,"b")
      end
      if index==1 and f==1 then S.cels[1].image=img else S:newCel(layers[index],f,img,Point(0,0)) end
    end
    for k=1,4 do draw(k,t[k]) end
    if fish then draw(5,nil) end
    draw(6,t[fish and 6 or 5])
    local tag=S:newTag(f,f)
    tag.name=(second and "Clay" or "Teal")..(fish and " - fishing" or " - standing")
  end
  local name="survivors-"..H
  local path=root.."/sources/"..name..".aseprite"
  S:saveAs(path)
  S:close()
  local opened=app.open(path)
  assert(#opened.frames==4 and #opened.layers==6 and #opened.tags==4)
  local sheet=Image(256,48,ColorMode.RGB)
  for n=1,4 do
    local flat=Image(64,48,ColorMode.RGB)
    flat:drawSprite(opened,n)
    sheet:drawImage(flat,Point(64*(n-1),0))
    local top,bottom=48,-1
    for pixel in flat:pixels() do
      if app.pixelColor.rgbaA(pixel())>0 then top=math.min(top,pixel.y) bottom=math.max(bottom,pixel.y) end
    end
    assert(bottom==39 and (n%2==0 or top==40-H),name.." height "..top.." "..bottom)
  end
  sheet:saveAs(root.."/sprites/"..name..".png")
  print(name.." verified 4 poses, 6 layers, 4 tags, anchor 20 40")
  opened:close()
end
paint(26,small)
paint(32,large)
