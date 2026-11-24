extends Control
# Code-native art: labels, stitch route and wrinkle removal remain legible
# without colour, audio, hovering or precision gestures.
var task: Dictionary = {}
var choice := ""
const INK := Color("62516c")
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
		draw_style_box(_panel(Color("d7ae80")),box.grow(-4))
		var label := Rect2(box.position+box.size*Vector2(0.2,0.27),box.size*Vector2(0.6,0.46))
		draw_style_box(_panel(PAPER),label)
		_symbol(choice if not choice.is_empty() else preload("res://scripts/customer_small_job.gd").target(task),label.get_center(),minf(label.size.x,label.size.y)*0.3)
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
		draw_colored_polygon(PackedVector2Array([center+Vector2(-0.8,0.5)*radius,center+Vector2(-0.5,-0.6)*radius,center+Vector2(0.8,-0.6)*radius,center+Vector2(0.5,0.5)*radius]),INK)
		draw_line(center+Vector2(-0.7,0.7)*radius,center+Vector2(0.6,-0.4)*radius,PAPER,2,true)
