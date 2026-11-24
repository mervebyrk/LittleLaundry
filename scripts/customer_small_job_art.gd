extends Control
# Code-native art: labels, stitch route and wrinkle removal remain legible
# without colour, audio, hovering or precision gestures.
var task: Dictionary = {}
var choice := ""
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
		var points := PackedVector2Array([Vector2(0.3,0.08),Vector2(0.42,0.12),Vector2(0.58,0.12),Vector2(0.7,0.08),Vector2(0.96,0.28),Vector2(0.8,0.46),Vector2(0.74,0.38),Vector2(0.74,0.93),Vector2(0.26,0.93),Vector2(0.26,0.38),Vector2(0.2,0.46),Vector2(0.04,0.28)])
		for index in range(points.size()): points[index]=box.position+points[index]*box.size
		draw_colored_polygon(points,Color("d8c5da"))
		draw_polyline(points,INK,2,true)
		if task.kind == "buttons":
			var route := PackedVector2Array()
			for index in range(3):
				var center := box.position+box.size*Vector2(0.5,0.35+0.2*index)
				route.append(center)
				draw_circle(center,7,GREEN if int(task.step)>index+1 else PAPER)
			if int(task.step)>2: draw_polyline(route.slice(0,mini(int(task.step)-1,3)),GREEN,3,true)
		else:
			for index in range(3):
				if index<int(task.step): continue
				var y: float = box.position.y+box.size.y*(0.38+index*0.18)
				draw_polyline(PackedVector2Array([Vector2(box.position.x+box.size.x*0.32,y),Vector2(box.position.x+box.size.x*0.45,y-5),Vector2(box.position.x+box.size.x*0.57,y+5),Vector2(box.position.x+box.size.x*0.68,y)]),INK,2,true)

func _packing_art(mark: String) -> void:
	var scale_factor := minf(size.x/100.0,size.y/88.0)
	draw_set_transform((size-Vector2(100,88)*scale_factor)*0.5,0,Vector2.ONE*scale_factor)
	# A folded linen bundle in a paper sleeve, tied with the workshop's sage ribbon.
	draw_style_box(_panel(Color(Design.INK,0.12)),Rect2(13,73,76,5))
	draw_style_box(_panel(Color("d9b38c")),Rect2(9,29,82,45))
	draw_style_box(_panel(Design.SAGE_LIGHT),Rect2(17,9,65,47))
	draw_style_box(_panel(Design.PAPER),Rect2(17,29,65,27))
	draw_line(Vector2(23,18),Vector2(76,18),Design.GREEN,1.2,true)
	for x in range(23,77,5): draw_line(Vector2(x,24),Vector2(x+2,24),Design.GREEN,0.8,true)
	var sleeve := PackedVector2Array([Vector2(9,34),Vector2(50,45),Vector2(91,34),Vector2(91,71),Vector2(9,71),Vector2(9,34)])
	draw_colored_polygon(sleeve,Color("e4c7a5"))
	draw_polyline(sleeve,Color("98765d"),1.4,true)
	draw_line(Vector2(11,69),Vector2(89,69),Color("c7a47f"),1,true)
	draw_rect(Rect2(38,10,9,62),Design.GREEN)
	draw_rect(Rect2(40,10,2,62),Color("a9c3ad"))
	draw_rect(Rect2(10,49,80,8),Design.GREEN)
	draw_line(Vector2(11,51),Vector2(88,51),Color("a9c3ad"),1,true)
	var bow_left := PackedVector2Array([Vector2(43,50),Vector2(28,40),Vector2(24,43),Vector2(28,49),Vector2(43,52)])
	var bow_right := PackedVector2Array([Vector2(43,50),Vector2(51,39),Vector2(57,41),Vector2(54,48),Vector2(43,52)])
	draw_colored_polygon(bow_left,Design.SAGE_LIGHT)
	draw_colored_polygon(bow_right,Design.SAGE_LIGHT)
	draw_polyline(bow_left,Design.GREEN_DARK,1.2,true)
	draw_polyline(bow_right,Design.GREEN_DARK,1.2,true)
	draw_circle(Vector2(43,51),3,Design.GREEN_DARK)
	draw_line(Vector2(45,51),Vector2(58,45),Color("98765d"),1.5,true)
	var tag := PackedVector2Array([Vector2(61,38),Vector2(87,38),Vector2(87,69),Vector2(54,69),Vector2(54,45),Vector2(61,38)])
	draw_colored_polygon(tag,Design.PAPER)
	draw_polyline(tag,Color("b39474"),1.2,true)
	draw_circle(Vector2(60,45),1.6,Color("b39474"))
	_symbol(mark,Vector2(72,55),10)

func _panel(color: Color) -> StyleBoxFlat:
	var panel := StyleBoxFlat.new()
	panel.bg_color=color
	panel.border_color=INK
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(8)
	return panel

func _symbol(id: String, center: Vector2, radius: float) -> void:
	if id == "star":
		var points := PackedVector2Array()
		for index in range(10): points.append(center+Vector2.from_angle(-PI/2+index*PI/5)*(radius if index%2==0 else radius*0.45))
		draw_colored_polygon(points,INK)
	elif id == "heart":
		draw_circle(center+Vector2(-0.32,-0.2)*radius,radius*0.5,INK)
		draw_circle(center+Vector2(0.32,-0.2)*radius,radius*0.5,INK)
		draw_colored_polygon(PackedVector2Array([center+Vector2(-0.8,0)*radius,center+Vector2(0.8,0)*radius,center+Vector2(0,0.95)*radius]),INK)
	else:
		draw_colored_polygon(PackedVector2Array([center+Vector2(-0.85,0.55)*radius,center+Vector2(-0.85,-0.05)*radius,center+Vector2(-0.55,-0.65)*radius,center+Vector2(0.1,-0.9)*radius,center+Vector2(0.85,-0.75)*radius,center+Vector2(0.8,-0.1)*radius,center+Vector2(0.5,0.5)*radius,center+Vector2(-0.2,0.7)*radius]),INK)
		draw_line(center+Vector2(-0.7,0.7)*radius,center+Vector2(0.6,-0.4)*radius,PAPER,2,true)
