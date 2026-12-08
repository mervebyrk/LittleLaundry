extends Control
# Code-native art: labels, stitch route and wrinkle removal remain legible
# without colour, audio, hovering or precision gestures.
var task: Dictionary = {}
var choice := ""
var garment_only := false
var work_progress := 0.0:
	set(value):
		work_progress=clampf(value,0.0,1.0)
		queue_redraw()
var packing_progress := 0.0:
	set(value):
		packing_progress=clampf(value,0.0,1.0)
		queue_redraw()
var parcel_has_contents := true:
	set(value):
		parcel_has_contents=value
		queue_redraw()
const Design = preload("res://scripts/design_tokens.gd")
const INK := Design.INK
const PAPER := Design.PAPER
const GREEN := Design.GREEN_DARK

func _init(work: Dictionary = {}, option: String = "") -> void:
	task = work.duplicate(true)
	choice = option
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(64,72)

func _draw() -> void:
	if task.is_empty(): return
	if garment_only:
		_garment(preload("res://scripts/customer_small_job.gd").target(task),Rect2(Vector2.ZERO,size))
		return
	var extent := Vector2(minf(size.x-10,(size.y-10)*1.35),size.y-10)
	var box := Rect2((size-extent)*0.5,extent)
	if choice.is_empty():
		# Work targets still use work_box(); the wood is only the lower layer.
		var board := work_box()
		var corners := PackedVector2Array([
			board.position + Vector2(12, 0), Vector2(board.end.x - 12, board.position.y),
			board.end, Vector2(board.position.x, board.end.y),
		])
		var shadow := PackedVector2Array()
		for corner in corners:
			shadow.append(corner + Vector2(0, 4))
		draw_colored_polygon(shadow, Color(Design.INK, 0.18))
		draw_colored_polygon(corners, Design.TABLE_WOOD)
		for row in range(1, 5):
			var depth := float(row) / 5.0
			draw_line(corners[0].lerp(corners[3], depth), corners[1].lerp(corners[2], depth), Color(INK, 0.16), 1.0, true)
		draw_polyline(PackedVector2Array([corners[0], corners[1], corners[2], corners[3], corners[0]]), INK, 1.5, true)
	if task.kind == "packing":
		_packing_art(choice if not choice.is_empty() else preload("res://scripts/customer_small_job.gd").target(task))

	elif task.kind == "buttons" and (not choice.is_empty() and not choice.begins_with("point_")):
		var center := box.get_center()
		var radius := minf(box.size.x,box.size.y)*0.36
		draw_circle(center,radius,Color("dfbd78"))
		draw_arc(center,radius,0,TAU,40,INK,2,true)
		if choice == "shank": draw_arc(center,radius*0.4,0,TAU,24,INK,4,true)
		else:
			for index in range(4 if choice == "four_holes" else 2):
				var offset := Vector2(-1 if index%2 == 0 else 1,-1 if index<2 else 1)*radius*0.3
				draw_circle(center+offset,3,INK)
	else:
		_draw_work()

func work_box() -> Rect2:
	var width := minf(size.x-8,320.0)
	return Rect2(Vector2((size.x-width)*0.5,4),Vector2(width,size.y-8))

# Sewing is a close-up of a shirt placket, not a button covering a shirt icon.
# Coordinates are shared with the accessible 48px touch targets.
func sewing_center() -> Vector2:
	var box:=work_box()
	return box.position+Vector2(box.size.x*0.5,clampf(box.size.y*0.42,sewing_radius()+8,box.size.y-sewing_radius()-44))

func sewing_radius() -> float:
	return minf(60.0,(work_box().size.y-60)*0.55)

func sewing_hole(column: int, row: int) -> Vector2:
	return sewing_center()+Vector2(-1 if column==0 else 1,-0.66 if row==0 else 0.66)*sewing_radius()*0.42

func work_point(index: int) -> Vector2:
	var box := work_box()
	if task.kind=="ironing":return box.position+Vector2(box.size.x*0.5+(index-1)*maxf(50.0,box.size.x*0.2),box.size.y*0.62)
	return sewing_center()+[Vector2(-30,0),Vector2(30,0),Vector2(0,sewing_radius()+18)][index]

func _draw_work() -> void:
	if task.kind=="buttons":
		_draw_sewing()
		return
	_draw_ironing()

func _draw_sewing() -> void:
	var box:=work_box()
	# Folded fabric, woven texture, stitched placket: a stable surface for the needle.
	var fabric:=Rect2(box.position+Vector2(8,0),box.size-Vector2(16,0))
	draw_style_box(_panel(Color("dce7db")),fabric)
	for x in range(int(fabric.position.x)+7,int(fabric.end.x),9):
		draw_line(Vector2(x,fabric.position.y+3),Vector2(x,fabric.end.y-3),Color(INK,0.018),1,true)
	for y in range(int(fabric.position.y)+7,int(fabric.end.y),9):
		draw_line(Vector2(fabric.position.x+3,y),Vector2(fabric.end.x-3,y),Color(INK,0.012),1,true)
	var seam_x:=box.get_center().x-sewing_radius()-19
	draw_line(Vector2(seam_x,box.position.y),Vector2(seam_x,box.end.y),Color("b9ccbb"),2,true)
	for y in range(int(box.position.y)+5,int(box.end.y)-5,10):
		draw_line(Vector2(seam_x-5,y),Vector2(seam_x-5,y+4),Color("8fa990"),1,true)
	var center:=sewing_center()
	var radius:=sewing_radius()
	var present: bool=int(task.step)>0
	if not present and work_progress==0:
		draw_arc(center,radius,0,TAU,64,Color(GREEN,0.35),2,true)
		return
	# The selected button settles onto the fabric; it does not simply appear.
	var settle:=1.0 if present else smoothstep(0.0,1.0,work_progress)
	var button_center:=center+Vector2(0,-12*(1-settle))
	draw_circle(button_center+Vector2(0,4),radius,Color(INK,0.10*settle))
	draw_circle(button_center,radius,Color("ecd4aa"))
	draw_arc(button_center,radius,0,TAU,64,Color("ae8b58"),1.6,true)
	draw_circle(button_center,radius-6,Color("dfbe87"))
	draw_arc(button_center,radius-9,PI*1.05,TAU*0.93,48,Color("fae8c7"),2,true)
	for column in range(2):
		for row in range(2):
			var hole:=sewing_hole(column,row)+button_center-center
			draw_circle(hole+Vector2(0,1),6.0,Color("b08b5d"))
			draw_circle(hole,4.4,Color("574b4a"))
	if not present:return
	var completed:=clampi(int(task.step)-1,0,3)
	if work_progress==0 and completed<2:
		# Only the next pair is marked; no numbered cards obscure the sewing.
		var from:=sewing_hole(completed,0)
		var to:=sewing_hole(completed,1)
		for point in [from,to]:draw_arc(point,9,0,TAU,32,GREEN,2,true)
		for dash in range(3):
			var weight: float=(dash+1)/4.0
			var point:=from.lerp(to,weight)
			draw_line(point+Vector2(0,-1),point+Vector2(0,1),Color(GREEN,0.6),1.5,true)
	elif work_progress==0 and completed==2:
		var knot:=work_point(2)
		draw_arc(knot,12,0,TAU,32,GREEN,2,true)
		draw_arc(knot,6,0,TAU,24,Color(GREEN,0.55),1.5,true)
	for column in range(2):
		if column<completed:_sewn_bar(sewing_hole(column,0),sewing_hole(column,1),1.0)
	if completed<2 and work_progress>0:
		_needle_pass(sewing_hole(completed,0),sewing_hole(completed,1),work_progress)
	elif completed==2 and work_progress>0:
		# A visible securing loop is simplified on the front for the game;
		# real final locking stitches are made behind the cloth.
		var knot:=work_point(2)
		var loop:=PackedVector2Array()
		var loop_radius:=lerpf(15.0,2.5,smoothstep(0.35,1.0,work_progress))
		for index in range(33):
			var angle:=TAU*index/32.0
			loop.append(knot+Vector2(cos(angle)*loop_radius,sin(angle)*loop_radius*0.55))
		draw_polyline(loop,GREEN,2.2,true)
		draw_line(center+Vector2(0,radius-4),knot,GREEN,2,true)
		if work_progress<0.85:_needle(knot+Vector2(lerpf(-22,20,work_progress),-8),Vector2(0.88,0.46),1.0)
	if completed>=3 or (completed==2 and work_progress>=0.999):
		draw_circle(work_point(2),3,GREEN)

func _sewn_bar(from: Vector2, to: Vector2, amount: float) -> void:
	for offset in [-1.8,0.0,1.8]:
		var shift:=Vector2(offset,0)
		draw_line(from+shift,to.lerp(from,1-amount)+shift,GREEN,1.4,true)
	draw_line(from+Vector2(-2,0),from.lerp(to,amount)+Vector2(-2,0),Color("8fb49b"),0.7,true)

func _needle_pass(from: Vector2, to: Vector2, progress: float) -> void:
	# Emerge -> travel with slack -> penetrate -> pull tight.
	# Thread joins two physical holes; the needle is occluded as it enters.
	var travel:=smoothstep(0.18,0.58,progress)
	var tip:=from.lerp(to,travel)+Vector2(30*sin(PI*travel),-8*sin(PI*travel))
	var visible:=smoothstep(0.0,0.16,progress)*(1-smoothstep(0.58,0.76,progress))
	var tightening:=smoothstep(0.60,1.0,progress)
	var endpoint:=tip if progress<0.58 else to
	var slack:=sewing_thread_slack(progress)
	var thread:=PackedVector2Array()
	for index in range(25):
		var weight:=index/24.0
		thread.append(from.lerp(endpoint,weight)+Vector2(slack*sin(PI*weight),0))
	draw_polyline(thread,GREEN,2,true)
	if tightening>0:_sewn_bar(from,to,tightening)
	if visible>0.01:_needle(tip,Vector2(-0.30,0.95).normalized(),visible)

func sewing_thread_slack(progress: float) -> float:
	# Both sides meet at 28px: no loop-size jump when tightening starts.
	return 28*sin(PI*0.5*smoothstep(0.18,0.58,progress)) if progress<0.60 else 28*(1-smoothstep(0.60,1.0,progress))

func _needle(tip: Vector2, direction: Vector2, visibility: float) -> void:
	var tail:=tip-direction*minf(28,sewing_radius()*0.6)*visibility
	draw_line(tail+Vector2(1,1),tip+Vector2(1,1),Color(INK,0.18),3,true)
	draw_line(tail,tip,Color("77828d"),2.6,true)
	draw_line(tail+Vector2(-0.6,0),tip,Color("f4f2e9"),0.9,true)
	draw_arc(tail+direction*4,1.5,0,TAU,12,INK,0.8,true)

func _draw_ironing() -> void:
	var box:=work_box()
	_work_shirt(box)
	for index in range(3):
		if index<int(task.step):continue
		var center:=work_point(index)
		var progress:=work_progress if index==int(task.step) else 0.0
		# The crease disappears behind the sole, not all at once by alpha.
		var sweep:=lerpf(-25,25,smoothstep(0.08,0.84,progress))
		var wrinkle:=PackedVector2Array([center+Vector2(-22,2),center+Vector2(-12,-5),center+Vector2(-2,3),center+Vector2(8,-4),center+Vector2(21,1)])
		for segment in range(wrinkle.size()-1):
			var first:=wrinkle[segment]
			var last:=wrinkle[segment+1]
			if progress>0:
				if last.x<=center.x+sweep:continue
				if first.x<center.x+sweep:first=first.lerp(last,(center.x+sweep-first.x)/(last.x-first.x))
			draw_line(first,last,Color(INK,0.65),1.8,true)
		if progress>0 and progress<0.999:
			var iron:=center+Vector2(sweep,-10-5*sin(PI*progress))
			var alpha:=minf(1.0,(1-progress)*8)
			draw_arc(iron+Vector2(-6,-25),4,PI*0.1,PI*1.2,12,Color(PAPER,alpha*0.75),1.8,true)
			draw_arc(iron+Vector2(5,-29),4,PI*0.1,PI*1.2,12,Color(PAPER,alpha*0.65),1.8,true)
			draw_set_transform(center + Vector2(sweep, 3), 0.0, Vector2(1.0, 0.24))
			draw_circle(Vector2.ZERO, 24, Color(INK, alpha * 0.17), true, -1.0, true)
			draw_set_transform(Vector2.ZERO)
			var sole:=PackedVector2Array([iron+Vector2(-24,12),iron+Vector2(-20,-3),iron+Vector2(12,-3),iron+Vector2(29,10),iron+Vector2(-24,12)])
			draw_colored_polygon(sole,Color("c7d7cf"))
			draw_polyline(sole,INK,1.6,true)
			draw_line(iron+Vector2(-23,9),iron+Vector2(26,8),Color("8d969f"),3,true)
			draw_arc(iron+Vector2(-1,-4),9,PI,TAU,16,INK,4,true)

func _work_shirt(box: Rect2) -> void:
	var points:=PackedVector2Array([Vector2(0.22,0.1),Vector2(0.38,0.08),Vector2(0.45,0.18),Vector2(0.55,0.18),Vector2(0.62,0.08),Vector2(0.78,0.1),Vector2(0.98,0.26),Vector2(0.84,0.45),Vector2(0.78,0.39),Vector2(0.78,0.94),Vector2(0.22,0.94),Vector2(0.22,0.39),Vector2(0.16,0.45),Vector2(0.02,0.26)])
	for index in range(points.size()):points[index]=box.position+points[index]*box.size
	draw_colored_polygon(points,Design.SAGE_LIGHT)
	points.append(points[0])
	draw_polyline(points,INK,1.7,true)
	draw_line(box.position+box.size*Vector2(0.26,0.88),box.position+box.size*Vector2(0.74,0.88),Design.GREEN,1,true)

# The flight uses the actual garment frame, not the wide Control or the entire
# parcel. The two render frames differ in size and vertical centre.
func packing_garment_global_rect() -> Rect2:
	if garment_only:return get_global_rect()
	var factor := minf(size.x/100.0,size.y/88.0)
	var origin := (size-Vector2(100,88)*factor)*0.5
	var frame := Rect2(5,0,90,88) if choice.is_empty() else Rect2(10,packing_progress*42,80,70-packing_progress*28)
	return get_global_transform()*Rect2(origin+frame.position*factor,frame.size*factor)

func _packing_art(garment: String) -> void:
	var scale_factor := minf(size.x/100.0,size.y/88.0)
	draw_set_transform((size-Vector2(100,88)*scale_factor)*0.5,0,Vector2.ONE*scale_factor)
	if choice.is_empty():
		# The order shows the actual garment, not an arbitrary matching token.
		_garment(garment,Rect2(5,0,90,88))
		return
	# Open laundry parcels expose different silhouettes above the paper sleeve.
	draw_style_box(_panel(Color(Design.INK,0.12)),Rect2(12,81,76,5))
	draw_style_box(_panel(Color("d9b38c")),Rect2(8,45,84,36))
	if parcel_has_contents: _garment(garment,Rect2(10,packing_progress*42,80,70-packing_progress*28))
	var top := lerpf(58.0,29.0,packing_progress)
	var sleeve := PackedVector2Array([Vector2(8,top),Vector2(50,top+6),Vector2(92,top),Vector2(92,81),Vector2(8,81),Vector2(8,top)])
	draw_colored_polygon(sleeve,Color("e4c7a5"))
	draw_polyline(sleeve,Color("98765d"),1.4,true)
	draw_line(Vector2(10,78),Vector2(90,78),Color("c7a47f"),1,true)
	draw_rect(Rect2(44,lerpf(62.0,30.0,packing_progress),8,lerpf(19.0,51.0,packing_progress)),Design.GREEN)
	draw_rect(Rect2(9,lerpf(69.0,54.0,packing_progress),82,6),Design.GREEN)
	var bow := PackedVector2Array([Vector2(48,72),Vector2(35,65),Vector2(30,68),Vector2(35,73),Vector2(48,72),Vector2(61,65),Vector2(66,68),Vector2(61,73),Vector2(48,72)])
	for index in range(bow.size()):bow[index]+=Vector2(0,-packing_progress*15.0)
	draw_polyline(bow,Design.GREEN_DARK,2,true)
	draw_circle(Vector2(48,72-packing_progress*15),2.5,Design.GREEN_DARK)

func _garment(kind: String, box: Rect2) -> void:
	var points: PackedVector2Array
	var color := Design.SAGE_LIGHT
	match kind:
		"shirt": points=PackedVector2Array([Vector2(24,10),Vector2(8,23),Vector2(18,39),Vector2(27,33),Vector2(27,72),Vector2(60,72),Vector2(60,33),Vector2(69,39),Vector2(79,23),Vector2(61,10),Vector2(51,10),Vector2(44,18),Vector2(35,10)])
		"trousers":
			points=PackedVector2Array([Vector2(22,8),Vector2(61,8),Vector2(68,74),Vector2(47,74),Vector2(41,37),Vector2(35,74),Vector2(14,74)])
			color=Color("b9aed0")
		_:
			points=PackedVector2Array([Vector2(14,12),Vector2(68,12),Vector2(68,71),Vector2(14,71)])
			color=Color("f4e2ba")
	for index in range(points.size()):points[index]=box.position+points[index]*box.size/80.0
	draw_colored_polygon(points,color)
	points.append(points[0])
	draw_polyline(points,INK,1.7,true)
	if kind == "towel":
		for y in [19,24,59,64]: draw_line(box.position+Vector2(17,y)*box.size/80.0,box.position+Vector2(65,y)*box.size/80.0,Color("bd936a"),1.6,true)
	elif kind == "trousers":
		draw_line(box.position+Vector2(23,18)*box.size/80.0,box.position+Vector2(60,18)*box.size/80.0,INK,1.3,true)
	else:
		draw_line(box.position+Vector2(30,63)*box.size/80.0,box.position+Vector2(57,63)*box.size/80.0,Color("7f9f7e"),1.2,true)

func _panel(color: Color) -> StyleBoxFlat:
	var panel := StyleBoxFlat.new()
	panel.bg_color=color
	panel.border_color=INK
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(8)
	return panel
