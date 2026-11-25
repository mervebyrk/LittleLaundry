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
const PAPER := Color("fff8eb")
const GREEN := Color("4b806b")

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

func work_point(index: int) -> Vector2:
	var box := work_box()
	if task.kind=="ironing":return box.position+Vector2(box.size.x*0.5+(index-1)*maxf(50.0,box.size.x*0.2),box.size.y*0.62)
	var spread:=Vector2(maxf(28.0,box.size.y*0.18),maxf(26.0,box.size.y*0.17))
	return box.get_center()+[Vector2(-spread.x,-spread.y),spread,Vector2(spread.x,-spread.y)][index]

func _draw_work() -> void:
	var box := work_box()
	if task.kind=="ironing":_work_shirt(box)
	else:_garment("shirt",box)
	if task.kind=="buttons":
		var center:=box.get_center()
		var radius:=box.size.y*0.42
		var present: bool=int(task.step)>0
		var amount:=1.0 if present else work_progress
		draw_circle(center,radius,Color(Color("e6c48c"),0.12+amount*0.88))
		draw_arc(center,radius,0,TAU,48,INK,1.8,true)
		if not present and work_progress==0:return
		var start:=center+Vector2(-maxf(28.0,box.size.y*0.18),maxf(26.0,box.size.y*0.17))
		for point in [start,work_point(0),work_point(1),work_point(2)]:draw_circle(point,4,INK)
		var completed:=maxi(0,int(task.step)-1)
		for index in range(3):
			var end:=work_point(index)
			if index<completed:draw_line(start,end,GREEN,3,true)
			elif index==completed and work_progress>0:
				var tip:=start.lerp(end,work_progress)
				draw_line(start,tip,GREEN,3,true)
				if work_progress<0.999:
					draw_line(tip+Vector2(-8,-15),tip,Color("8a8b96"),3,true)
					draw_circle(tip+Vector2(-7,-13),2,PAPER)
			start=end
	else:
		for index in range(3):
			var center:=work_point(index)
			if index<int(task.step):
				draw_line(center+Vector2(-7,0),center+Vector2(-2,5),GREEN,2,true)
				draw_line(center+Vector2(-2,5),center+Vector2(8,-5),GREEN,2,true)
				continue
			var amount:=work_progress if index==int(task.step) else 0.0
			var color:=Color(INK,1.0-amount)
			draw_polyline(PackedVector2Array([center+Vector2(-12,0),center+Vector2(-5,-5),center+Vector2(4,4),center+Vector2(12,0)]),color,2,true)
			if amount>=0.999:
				draw_line(center+Vector2(-7,0),center+Vector2(-2,5),GREEN,2,true)
				draw_line(center+Vector2(-2,5),center+Vector2(8,-5),GREEN,2,true)
			if index==int(task.step) and amount>0 and amount<0.999:
				var iron:=center+Vector2(lerpf(-18,18,amount),-5)
				var sole:=PackedVector2Array([iron+Vector2(-17,5),iron+Vector2(-12,-8),iron+Vector2(9,-8),iron+Vector2(20,5),iron+Vector2(-17,5)])
				draw_colored_polygon(sole,Design.SAGE_LIGHT)
				draw_polyline(sole,INK,1.5,true)
				draw_arc(iron+Vector2(-1,-7),7,PI,TAU,16,INK,3,true)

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
