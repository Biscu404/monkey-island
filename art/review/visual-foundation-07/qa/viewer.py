from pathlib import Path
import sys
dest=Path(sys.argv[1])
s=Path('sources/VF06/beach.gd.txt').read_text()
def cut(x,y,new):
 global s
 i=s.index(x);j=s.index(y,i)
 s=s[:i]+new+s[j:]
cut('const NEW=', 'const STYLES','''const NEW=[preload("res://TealA06.png")]
''')
s=s.replace('"Hybrid"]','"Hybrid 5"]').replace('"Live A / B / C"]','"Live A / B / C","Posture","Shade","Playback","Direction"]')
s=s.replace('var counts=1','var counts=0').replace('var eye=1','var eye=0').replace('var spinrate=1','var spinrate=0').replace('var snapping=false','var old_face=14\nvar old_delay=0.0').replace('var onion=false','var onion=0')
s=s.replace('func _input(e):','''var dragging=-1
var opts=[24,78,1,1]
var tags=true
var ambient=2
var slow_phase=0.0
const CYAN=Color("00eaff")
const ORANGE=Color("ff872d")
func _mouse(pt,down,press):
 if not down:
  dragging=-1
  return
 if not hud or not metrics: return
 var x=pt.x-get_viewport_rect().size.x*.5+490
 var y=pt.y-get_viewport_rect().size.y+138
 if press:
  if y>=8 and y<44:
   if x>14 and x<146: onion=onion^1
   elif x>=146 and x<278: onion=onion^2
   elif x>=278 and x<413: tags=not tags
   elif x>=790 and x<975: _resume()
  if y>=49 and y<=124 and x>0 and x<980: dragging=floori(x/245)
 if dragging>=0:
  var low=[0,5,1,1][dragging]
  var high=[34,100,7,7][dragging]
  opts[dragging]=roundi(lerpf(low,high,clampf((x-dragging*245-23)/199,0,1)))
 queue_redraw()
func _resume():
 paused=false
 automatic=0
 manual=false
 pinned=0
 dragging=-1
 mode=0
 camera=person
 cam_mode=0
 queue_redraw()
func _input(e):
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT: _mouse(e.position,e.pressed,true)
 if e is InputEventMouseMotion and dragging>=0: _mouse(e.position,(e.button_mask&MOUSE_BUTTON_MASK_LEFT)!=0,false)
'''.replace('\n ','\n\t').replace('\t ','\t\t').replace('\t ','\t\t').replace('\t ','\t\t'))
cut('\t\tKEY_V:', '\t\tKEY_PERIOD:', '''		KEY_V: look=(look+1)%3
		KEY_X: isolate=(isolate+1)%FILTER.size()
		KEY_Y: guides=not guides
		KEY_O: onion=(onion+1)%4
		KEY_L: leg=(leg+1)%3
		KEY_Z: gear=not gear
		KEY_D,KEY_A,KEY_W,KEY_S:
			if paused or pinned or automatic or manual: _resume()
		KEY_BACKSLASH: _resume()
		KEY_BRACKETLEFT: ambient=(ambient+1)%3
''')
s=s.replace('onion=false','onion=0').replace('eye=1','eye=0').replace('counts=1','counts=0').replace('spinrate=1','spinrate=0').replace('snapping=false','''who=0
			ambient=2
			shade=false
			hud=true
			face=[16,0,14]
			goal=[16,0,14]
			old_face=14
			old_delay=0.0
			delay=[0.0,0.0,0.0]
			state=0
			brake=0
			phase=0
			rest=0
			clock=0
			spinclock=0
			slow_phase=0
			dragging=-1
			opts=[24,78,1,1]
			tags=true''').replace('KEY_K: snapping=not snapping','KEY_F2: mode=0 if mode==15 else 15\n		KEY_F3: mode=0 if mode==16 else 16')
s=s.replace('if automatic or mode==4','if automatic or mode==4 or manual and state==0').replace('clock+=delta*','slow_phase+=float(delta)/n*.25\n				clock+=delta*').replace('if look==0: look=1','pass')
s=s.replace('if vec.y!=0 else goal[2] in [6,10]','if vec.y!=0 else goal[2] in [6,8,10]').replace('		for i in [1,2]:','''		var old_goal=goal[2]
		old_delay-=t
		var gap=posmod(old_goal-old_face+8,16)-8
		if not pivot: old_face=old_goal
		elif gap and old_delay<=0:
			var stride=2 if absi(gap)<=4 else 4
			if turn_study==0: stride=maxi(stride,ceili(absi(gap)/2.0))
			if turn_study==2: stride=1 if absi(gap)<=4 else 2
			old_face=posmod(old_face+signi(gap)*mini(stride,absi(gap)),16)
			old_delay=[.046,.038,.019][turn_study]
		if vec.x==0 and vec.y<0: goal[2]=8
		if vec.x==0: face[2]=goal[2]
		for i in [1,2]:''')
s=s.replace('if state==0: phase=.25','if state==0: phase=.25; slow_phase=.25').replace('		phase=fposmod(phase+t','		slow_phase=fposmod(slow_phase+.25*t/(.72 if state==1 else .48),1.0)\n		phase=fposmod(phase+t')
s=s.replace('TealB06','TealB07').replace('TealC06','TealC07').replace('var unit=z if snapping else 1','var unit=1').replace('func _part(','''var ghost=false
var mask
func _part(''').replace('draw_texture_rect_region(PARTS,','draw_texture_rect_region(mask if ghost else PARTS,')
s=s.replace('	_make_beach()','''	var alpha=PARTS.get_image()
	alpha.convert(Image.FORMAT_RGBA8)
	var white=Image.create_empty(alpha.get_width(),alpha.get_height(),false,Image.FORMAT_RGBA8)
	white.fill(Color.WHITE)
	var stencil=Image.create_empty(alpha.get_width(),alpha.get_height(),false,Image.FORMAT_RGBA8)
	stencil.blit_rect_mask(white,alpha,Rect2i(Vector2i.ZERO,alpha.get_size()),Vector2i.ZERO)
	mask=ImageTexture.create_from_image(stencil)
	_make_beach()''',1)
cut('	if variant==0:', '	var lower=', '''	var prefix=["Teal","Clay"][who]+["A_","B_","C_"][variant]
	var q="" if on else "q"
	var study=["","restore","upright"][int(arms)]
	var far=study+"far"+q
	var near=study+"near"+q
''')
s=s.replace('if view==6: tint=Color(.045,.09,.12,tint.a)','if view==6: tint=tint if ghost else Color(.045,.09,.12,tint.a)').replace('layers.append_array([near,"head"+str(iris),"tail"+q])','''layers.append(near)
			if study=="upright": layers.append("uprighthead"+q)
			else: layers.append_array(["head"+str(iris),"tail"+q])''')
cut('	if guides and tint','func _draw():','''	if guides and legs!=0:
		ghost=false
		_part(p,z,prefix+("dguide" if legs==2 and study=="" and on else study+"guide"+q),idx,Color.WHITE)
func _sprite(p,z,idx,on,variant,iris,arms,legs,equip,view,light=-1):
	var lighting=ambient if light<0 else light
	var tint=[Color.WHITE,Color("8ba3a9"),Color("a7b9ba")][lighting] if shade or light>=0 else Color.WHITE
	if onion:
		var d=floori(idx/80.0)
		var local_idx=idx%80
		var cycle_state=0 if local_idx<8 else (1 if local_idx<44 else 2)
		var relative=local_idx-(36 if cycle_state==2 else 0)
		var total=8 if relative<16 else (12 if relative<28 else 16)
		var start=d*80 if not cycle_state else _index(d,cycle_state,total,0)
		for side in 2:
			if not (onion & (1<<side)): continue
			var offset=opts[2+side]*(-1 if side==0 else 1)
			var neighbor=start+posmod(idx-start+offset,total)
			var label=neighbor-start+1
			if idx>=1440 or automatic or manual and not cycle_state:
				var turn=posmod((idx-1440 if idx>=1440 else d)+offset,16)
				neighbor=1440+turn if idx>=1440 else turn*80+local_idx
				label=DIR[turn]
			var color=Color(CYAN if side==0 else ORANGE,opts[1]*.01)
			var spot=p+Vector2((-1 if side==0 else 1)*opts[0]*z,0)
			ghost=true
			_paint(spot,z,neighbor,on,variant,iris,arms,legs,equip,view,color)
			ghost=false
			if hud and tags and opts[0]*z>=57 and mode!=4:
				_panel(spot.x-28,spot.y-36*z-18,56,21)
				_text(spot+Vector2(0,-36*z-3),("−" if side==0 else "+")+str(abs(offset))+"  "+str(label),12,Color(color,1),true)
	_paint(p,z,idx,on,variant,iris,arms,legs,equip,view,tint)
func _four():
	return (1 if goal[0]==17 else 15) if old_face==0 else old_face
''')
s=s.replace('and look!=0','').replace('if shade else Color.WHITE','if shade or mode==16 else Color.WHITE')
s=s.replace('if mode==14:', 'if mode in [14,16]:',1).replace('if mode in [14,16]:\n		var spacing','if mode in [14,16]:\n		if onion: z=mini(z,maxi(1,floori(size.x/(3.0*(32+opts[0]*2)))))\n		var spacing').replace('minf(54*z','minf((54+opts[0]*2 if onion else 54)*z')
s=s.replace('if style==2 and j else','if style==2 else').replace('secondary,j,eye,false,leg if leg!=2 or absf(last_dir.x)<.01 else 1,true,0)','secondary,j if mode==14 else look,eye,0,leg,gear,isolate,j if mode==16 else -1)').replace('LOOK[j],13,GOLD','LOOK[j] if mode==14 else ["VF06","Matched","Lifted"][j],13,GOLD')
s=s.replace('["VF05  Hybrid","VF06  Hybrid"]','["VF06   /   4","VF07   /   5"]').replace('["VF05 arms","VF06 arms"]','["VF06","05 hands","New fist"]').replace('["Slow","Normal","Rapid"]][mode]','["Slow","Normal","Rapid"],[],["VF06","Balanced","Upright"],[],["Normal","Quarter speed"],["Four","Five"]][mode]')
s=s.replace('var arms=false','var arms=0').replace('face[2] if j==0','_four() if j==0').replace('			3: arms=j==0','''			3,15:
					variant=0 if j==0 else 1
					if mode==3 and j==1: arms=1
					if mode==15 and j==2: arms=2
					iris=0
					legs=1
				17: cell=_index(d,maxi(1,state),n,(phase if j==0 else slow_phase) if state else fposmod(clock/(.72 if j==0 else 2.88),1))
				18: cell=_index(face[1] if manual else (_four() if j==0 else _hybrid()),state,n,phase)''')
s=s.replace('fposmod(clock/(.72 if j==0 else .48),1)','phase if state else fposmod(clock/.72,1)')
s=s.replace('if hud and z<=6:', 'if hud and z<=12:').replace('if mode!=9 else','if mode!=9 else')
s=s.replace('			var tile=Color','''			if onion: scale_px=mini(scale_px,maxi(1,floori((w-10)/(32+opts[0]*2))))
			var tile=Color''')
s=s.replace('var center=(size*.5+Vector2(0,15*z)).round()','''if metrics and hud: z=mini(z,floori((size.y-280)/42))
	var center=(size*.5+Vector2(0,15*z-(40 if hud and metrics else 0))).round()''')
s=s.replace('var rows=2 if mode==4 else 1','var rows=2 if mode==4 else 1\n		var available=size.y-(108 if hud and metrics else 0)').replace('(size.y-162)/rows','(available-162)/rows').replace('(size.y-rows*h)','(available-rows*h)')
cut('	_panel(mid-480','func _assert','''	_panel(mid-490,14,980,48)
	_text(Vector2(mid-467,45),"VF 07    /    "+["TEAL","CLAY"][who],16,accent)
	_text(Vector2(mid-300,45),("Rotation" if manual else STYLES[style])+"   /   "+DIR[d],16)
	_text(Vector2(mid-65,45),MODES[mode],16,GOLD)
	_text(Vector2(mid+130,45),STATES[state]+"   "+str(_idle()+1 if not state else floori(phase*n)+1)+" / "+str(8 if not state else n),16)
	_text(Vector2(mid+300,45),shown+"    "+str(int(RATE[rate]*100))+"%    "+("Dusk" if shade or mode==16 else "Day"),16)
	if paused:
		_panel(mid-210,66,420,32,Color("873a24"))
		_text(Vector2(mid,88),"PAUSED     Space resumes     WASD returns to beach",15,WHITE,true)
	if not metrics:
		_panel(mid-490,size.y-59,980,43)
		_text(Vector2(mid,size.y-32),"WASD   Move      Shift   Run      1–3   Style      C   Compare      R   Turn      P   Loop      Wheel   Zoom      Space   Pause      Tab   Inspect",15,WHITE,true)
		return
	var y=size.y-138
	var x=mid-490
	_panel(x,y,980,126)
	for i in 3:
		var active=[onion&1,onion&2,tags][i]
		var col=[CYAN,ORANGE,GOLD][i]
		_panel(x+14+i*132,y+10,126,32,Color("28525a") if active else Color("142728"))
		_text(Vector2(x+77+i*132,y+31),["Previous","Next","Labels"][i]+("   ON" if active else "   –"),14,col,true)
	_text(Vector2(x+421,y+30),LOOK[look]+"   /   "+FILTER[isolate]+"   /   "+EYES[eye],14)
	_panel(x+792,y+10,174,32,Color("23635d"))
	_text(Vector2(x+879,y+31),"Return to beach",15,WHITE,true)
	for i in 4:
		var xx=x+23+i*245
		var col=[WHITE,GOLD,CYAN,ORANGE][i]
		var ratio=inverse_lerp(float([0,5,1,1][i]),float([34,100,7,7][i]),float(opts[i]))
		_text(Vector2(xx,y+73),["Spacing","Opacity","Before","After"][i],15,col)
		_text(Vector2(xx+163,y+73),str(opts[i])+[" px","%","",""][i],14)
		draw_line(Vector2(xx,y+96),Vector2(xx+199,y+96),Color("45626a"),5)
		draw_line(Vector2(xx,y+96),Vector2(xx+ratio*199,y+96),col,5)
		draw_circle(Vector2(xx+ratio*199,y+96),8,col)
	if mode==0 and z<7:
		var lines=["INSPECTION","O   Neighbours    Y   Joints","X   Isolate    Z   Satchel","Q E   Rotate   R   Spin","P   Loop    T   Speed","Arrows   Step    N   Poses","6   Fists    F2   Posture","F3   Shade    B   Survivor","Backspace   Reset"]
		_panel(16,112,224,253)
		for i in lines.size(): _text(Vector2(32,141+i*26),lines[i],14,GOLD if i==0 else WHITE)
''')
s=s.replace('.111,Vector2.ZERO','.241,Vector2.ZERO').replace('	_key(KEY_K)\n','').replace('counts==2 and snapping','counts==1').replace('onion=i==3','onion=3 if i==3 else 0').replace('style==2 and counts==1','style==2 and counts==0').replace('Vector2.UP,Vector2.LEFT,Vector2.DOWN','Vector2.UP,Vector2.LEFT,Vector2.DOWN,Vector2.RIGHT,Vector2(1,-1)').replace('in [2,6,10,14]','in [2,6,8,10,14]').replace('state,12,phase','state,8,phase').replace('VF06 ", "FAIL','VF07 ", "FAIL')
s=s.replace('	for heading in [Vector2(1,1)', '''	for side in [-1,1]:
		for prior in [0,-1]:
			for i in 12: _tick(.02,Vector2(side,prior),true)
			_tick(.016,Vector2.DOWN,true)
			_assert(_hybrid()==(2 if side<0 else 14),"slide")
			_tick(.016,Vector2.UP,false)
			_assert(_hybrid()==8 and _four()!=8,"north")
			_tick(.016,Vector2.DOWN,false)
			_assert(_hybrid()==(2 if side<0 else 14),"remember")
	print("Lateral memory, north and slide tested")
	_key(KEY_BACKSPACE)
	_key(KEY_HOME)
	for heading in [Vector2(1,1)''')
cut('		var sequence=Image','	hud=true\n	_key(KEY_ENTER)', '''		for heading in [Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			for j in 8:
				_tick(.06,heading,true)
				await RenderingServer.frame_post_draw
		await _capture(folder,"abc"+str(actor))
''')
s=s.replace('	print("VF07 ",','''	_key(KEY_BACKSPACE)
	_key(KEY_HOME)
	_key(KEY_TAB)
	_key(KEY_P)
	_key(KEY_P)
	_key(KEY_RIGHT)
	_assert(paused,"arrow pause")
	var pt=get_viewport_rect().size*Vector2(.5,1)-Vector2(490,138)
	for i in 4:
		_mouse(pt+Vector2(23+245*i,96),true,true)
		_assert(opts[i]==[0,5,1,1][i],"slider min")
		_mouse(pt+Vector2(222+245*i,96),true,false)
		_assert(opts[i]==[34,100,7,7][i],"slider max")
		_mouse(pt,false,false)
		_assert(dragging==-1,"release")
	_mouse(pt+Vector2(60,25),true,true)
	_mouse(pt+Vector2(200,25),true,true)
	_assert(onion==3,"both buttons")
	for i in 4:
		_key(KEY_O)
		_assert(onion==i,"onion order")
		await _capture(folder,"onion"+str(i))
	opts=[25,80,1,1]
	for j in 4: _key(KEY_PLUS)
	guides=true
	for i in 8:
		isolate=i
		await _capture(folder,"joints"+str(i))
	_key(KEY_D)
	_assert(not paused and pinned==0 and not manual and not automatic,"fresh movement")
	_tick(.03,Vector2.RIGHT,false)
	_assert(person.x>START.x,"resumed")
	_key(KEY_BACKSPACE)
	_key(KEY_HOME)
	_key(KEY_F3)
	for item in [[376,254],[346,158],[252,252],[365,98],[393,328],[540,124]]:
		person=Vector2(item[0],item[1])
		camera=person
		await _capture(folder,"shade"+str(item[0]))
	_key(KEY_BACKSPACE)
	_key(KEY_HOME)
	_assert(not shade and not onion and not paused and eye==0 and spinrate==0 and counts==0 and who==0 and not metrics and gear and not guides,"reset")
	print("Slider, labels, layers, reset, movement recovery and six shade locations exercised")
	print("VF07 ",''')
s=s.replace('id%64','id%128').replace('id/64.0','id/128.0')
s=s.replace('			look=variant\n','			look=variant\n			eye=1 if variant==0 else 0\n')
s=s.replace('if mode==0 and z<7:', 'if mode==0 and z<7 and (not onion or z*(opts[0]+16)<mid-250):')
s=s.replace('var variant=maxi(1,look)','var variant=look').replace('			pass\n','').replace('		if paused or pinned or automatic or manual: _resume()', '		if paused or pinned or automatic or manual: _resume()')
s=s.replace('if paused or pinned or automatic or manual: _resume()', 'if paused: _resume()\n			else:\n				pinned=0\n				automatic=0\n				manual=false')
s=s.replace('if mode==1 or (mode==10 and not manual):','if mode in [1,10,18] and not manual:')
s=s.replace('phase=float(posmod(floori(phase*n)+delta,n))/n','phase=float(posmod(floori(phase*n+.000001)+delta,n))/n')
cut('	var alpha=PARTS','	_make_beach()', '''	var fx=ShaderMaterial.new()
	fx.shader=preload("res://ink.gdshader")
	material=fx
''')
(dest/'ink.gdshader').write_text("""shader_type canvas_item;
varying vec4 ink;
void vertex() { ink = COLOR; }
void fragment() {
 if (abs(TEXTURE_PIXEL_SIZE.x - 1.0/4096.0) < .0000001 && TEXTURE_PIXEL_SIZE.y < .0004) {
  vec4 raw = texture(TEXTURE, UV);
  float value = dot(raw.rgb,vec3(.299,.587,.114));
  if (ink.r < .01 && ink.b > .99 || ink.r > .99 && ink.b < .2) {
   COLOR = vec4(ink.rgb * (.49 + .65 * value), raw.a * ink.a);
  } else if (ink.b > .6 && ink.b < .8 && ink.r > .5) {
   COLOR = vec4(mix(raw.rgb,vec3(value),.17)*ink.rgb,raw.a*ink.a);
  }
 }
}
""")
s=s.replace('mask if ghost else PARTS','PARTS').replace('var mask\n','').replace('else: layers.append("shadow")','elif not ghost: layers.append("shadow")')
s=s.replace('	paused=false\n	automatic=0','	paused=false\n	isolate=0\n	guides=false\n	onion=0\n	metrics=false\n	automatic=0')
s=s.replace('		if paused: _resume()', '		if paused: _resume()')
s=s.replace('var old_delay=0.0','var old_delay=0.0\nvar old_goal=14').replace('var old_goal=goal[2]','old_goal=goal[2]').replace('		face[2]=goal[2]\n','		face[2]=goal[2]\n		old_face=old_goal\n').replace('			old_face=14','			old_goal=14\n			old_face=14')
s=s.replace('		KEY_TAB: metrics=not metrics','		KEY_TAB:\n			hud=true\n			metrics=not metrics\n			dragging=-1')
s=s.replace('if mode==0 and z<7 and','if mode==0 and z<7 and')
s=s.replace('if not metrics:\n		_panel(mid-490','''if not metrics:
		if not paused:
			var desc=LOOK[look]+"     /     "+EYES[eye]+"     /     "+FILTER[isolate]+"     /     "+("Satchel" if gear else "No bag")+"     /     "+["Auto","Walk loop","Run loop"][pinned]
			if shade: desc+="     /     "+["Original","Matched","Lifted"][ambient]
			_panel(mid-305,68,610,29)
			_text(Vector2(mid,88),desc,14,WHITE,true)
		_panel(mid-490''')
s=s.replace('var h=floor(minf((available-162)/rows','var h=floor(minf((available-210)/rows').replace('var center=(size*.5','var center=(size*.5')
s=s.replace('var z=clampi(_base()+zoom,1,_max_zoom())','''var z=clampi(_base()+zoom,1,_max_zoom())
	if hud: z=mini(z,maxi(1,floori((size.y-200)/42)))
	if onion and mode==0: z=mini(z,maxi(1,floori((size.x-28)/(32+opts[0]*2))))''')
s=s.replace('		_panel(16,112,224,253)','		_panel(16,112,224,253)')
s=s.replace('	_assert(not shade and not onion','''	# Verify real input dispatch in addition to the direct test of the drag calculations.
	_key(KEY_TAB)
	var button=InputEventMouseButton.new()
	button.button_index=MOUSE_BUTTON_LEFT
	button.position=pt+Vector2(23,96)
	button.pressed=true
	_input(button)
	var motion=InputEventMouseMotion.new()
	motion.position=pt+Vector2(222,96)
	motion.button_mask=MOUSE_BUTTON_MASK_LEFT
	_input(motion)
	button.pressed=false
	_input(button)
	_assert(dragging==-1 and opts[0]==34,"mouse drag")
	_key(KEY_BACKSPACE)
	_key(KEY_P)
	_key(KEY_P)
	for i in 5: _key(KEY_PLUS)
	for j in [2,3,15]:
		mode=j
		for f in [0,2,4,6]:
			phase=f/8.0
			await _capture(folder,"study"+str(j)+"-"+str(f))
	_key(KEY_BACKSPACE)
	for n in 3:
		counts=n
		for gait in 3:
			state=gait
			for view in 8:
				isolate=view
				guides=true
				for variant in 4:
					onion=variant
					opts[0]=0 if view%2 else 34
					_key(KEY_RIGHT)
					await RenderingServer.frame_post_draw
	_key(KEY_BACKSPACE)
	_assert(not shade and not onion''')
cut('	if guides and legs!=0:', 'func _sprite(','''	if guides and legs!=0:
		var set_id="A" if variant==0 else study if study!="" else "direct" if legs==2 else "B"
		var points=JOINTS[set_id+q][idx]
		var stride=2 if variant==0 else 4
		for j in range(points.size()>>1):
			var limb=0 if j<4 else 1 if j<4+stride else 2
			if view==1 and limb!=2 or view==2 and limb!=1 or view==3 and limb==0 or view==7 and limb!=0: continue
			var part_id=j%2 if j<4 else (j-4)%stride
			if view==4 and part_id!=0: continue
			var col=Color("31f1e8") if limb==2 or j in [2,3] else Color("ff4985")
			if part_id==2: col=Color.WHITE
			if part_id==3: col=GOLD
			var at=p.round()+Vector2(points[j*2],points[j*2+1])*z
			if z>=5: draw_rect(Rect2(at-Vector2.ONE,Vector2.ONE*(z+2)),Color("112836"))
			draw_rect(Rect2(at,Vector2.ONE*z),col)
var JOINTS=JSON.parse_string(preload("res://marks.gd").RAW)
''')
s=s.replace('	_paint(p,z,idx,on,variant,iris,arms,legs,equip,view,tint)','''		if hud and tags and opts[0]*z>=57 and mode!=4:
			_panel(p.x-28,p.y-36*z-18,56,21)
			_text(p+Vector2(0,-36*z-3),"Now",12,WHITE,true)
	_paint(p,z,idx,on,variant,iris,arms,legs,equip,view,tint)''')
s=s.replace('	if mode==0 and z<7 and','''	if not paused:
		_panel(mid-461,67,922,30)
		var status="F   "+["Follow","Fixed","Ease"][cam_mode]+"      U   "+(["Quick","Middle","Fine"][turn_study] if pivot else "Direct")+"      .   "+["Slow","Mid","Fast"][spinrate]+"      M   "+("Live" if secondary else "Still")+"      L   "+["Original","Refined","Vertical"][leg]+"      Z   "+("On" if gear else "Off")+"      [   "+["Original","Matched","Lifted"][ambient]
		_text(Vector2(mid,88),status,14,WHITE,true)
	if mode==0 and z<7 and''')
s=s.replace('if mode==0 and z<7 and (not onion or z*(opts[0]+16)<mid-250):','if mode==0 and z<7 and (not onion or z*(opts[0]+16)<mid-250):')
s=s.replace('var z=clampi(_base()+zoom,1,_max_zoom())','var z=clampi(_base()+zoom,1,_max_zoom())')
s=s.replace('var mag=z*.75','if mode in [14,16] and onion: z=mini(z,maxi(1,floori(size.x/(3.0*(32+opts[0]*2)))))\n	var mag=z*.75').replace('		if onion: z=mini(z,maxi(1,floori(size.x/(3.0*(32+opts[0]*2)))))\n','')
s=s.replace('if hud and z<=12:', 'if hud and z<=18:').replace('var spacing=minf((54+opts[0]*2 if onion else 54)*z,(size.x-32*z)/2)','var spacing=minf(maxf(115,(54+opts[0]*2 if onion else 54)*z),(size.x-(32+opts[0]*2 if onion else 32)*z)/2)')
s=s.replace('if shoot','if shoot')
s=s.replace('	_key(KEY_BACKSPACE)\n	_assert(not shade and not onion','''	_key(KEY_BACKSPACE)
	_key(KEY_P)
	_key(KEY_P)
	_key(KEY_R)
	_key(KEY_O)
	_key(KEY_O)
	_key(KEY_O)
	for i in 4: _key(KEY_PLUS)
	_tick(.24,Vector2.ZERO,false)
	await _capture(folder,"spin-neighbors")
	_key(KEY_LEFT)
	_assert(paused and automatic!=0,"pause rotation")
	_key(KEY_SPACE)
	_tick(.25,Vector2.ZERO,false)
	_assert(not paused and manual,"resume rotation")
	_key(KEY_BACKSPACE)
	_key(KEY_HOME)
	for test in [[376,254],[346,158],[252,252],[365,98],[393,328],[540,124]]:
		person=Vector2(test[0],test[1])
		camera=person
		for value in 3:
			ambient=value
			shade=true
			await _capture(folder,"light"+str(test[0])+"-"+str(value))
	_key(KEY_BACKSPACE)
	_assert(not shade and not onion''')
s=s.replace('[393,328]','[393,402]').replace('[540,124]','[540,124]')
s=s.replace('	_assert(not shade and not onion', '''	var film=Image.create_empty(5*42*z,16*44*z,false,Image.FORMAT_RGBA8)
	var headings=[Vector2(-1,1),Vector2(1,1),Vector2(-1,-1),Vector2(1,-1),Vector2.UP]
	for actor in 2:
		who=actor
		hud=false
		for i in 5:
			for k in 10: _tick(.02,headings[i],false)
			for gait in [1,2]:
				state=gait
				for f in 8:
					person=START
					camera=START
					phase=f/8.0
					queue_redraw()
					await RenderingServer.frame_post_draw
					var shot=get_viewport().get_texture().get_image()
					if shot.get_format()!=film.get_format(): shot.convert(film.get_format())
					film.blit_rect(shot,Rect2i(shot.get_size()/2-Vector2i(21,22)*z,Vector2i(42,44)*z),Vector2i(i*42*z,((gait-1)*8+f)*44*z))
		_assert(film.save_png(folder+"/"+str(film.get_width())+"-sheet"+str(actor)+".png")==OK,"movement strip")
	_key(KEY_BACKSPACE)
	_assert(not shade and not onion''')
(dest/'beach.gd').write_text(s,encoding='utf-8')

