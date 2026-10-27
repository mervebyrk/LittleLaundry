extends Control

# A single illustrated floor plan; hit areas share the same normalized room bounds.
signal station_pressed(id: String)
const D = preload("res://scripts/design_tokens.gd")
const Machine = preload("res://scripts/station_area.gd")
const SHIRT = preload("res://assets/generated/clean_white_shirt.png")
const SOAP = preload("res://assets/art/products_3d/liquid_soap.png")
var active_station := "care"
var rooms: Array[Rect2] = []
var buttons: Array[Button] = []
var scene_height := 460.0

func _ready() -> void:
	custom_minimum_size = Vector2(0, scene_height)
	for id in ["care", "wash", "dry", "fold"]:
		var button := Button.new()
		button.name = "Enter_" + id
		button.text = tr({"care":"Bakım masası", "wash":"Yıkama odası", "dry":"Kurutma alanı", "fold":"Katlama alanı"}[id])
		button.custom_minimum_size.y = 48
		button.add_theme_font_size_override("font_size", 13)
		var active: bool = id == active_station
		for state in ["normal", "hover", "pressed", "disabled"]:
			var style := StyleBoxFlat.new()
			style.bg_color = D.GREEN_DARK if active else D.PAPER
			style.set_corner_radius_all(14)
			style.set_border_width_all(2 if active else 1)
			style.border_color = D.GREEN_DARK if active else D.TILE_EDGE
			button.add_theme_stylebox_override(state, style)
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "font_disabled_color"]:
			button.add_theme_color_override(state, Color.WHITE if active else D.INK)
		button.pressed.connect(func() -> void: station_pressed.emit(id))
		buttons.append(button)
		add_child(button)
	resized.connect(_layout)
	_layout()

func _layout() -> void:
	rooms.clear()
	var gap := 8.0
	var w := (size.x - gap * 3) / 2.0
	var h := (size.y - gap * 3) / 2.0
	for i in range(4):
		var rect := Rect2(gap + (i % 2) * (w + gap), gap + (i / 2) * (h + gap), w, h)
		rooms.append(rect)
		if i < buttons.size():
			buttons[i].position = rect.position + Vector2(4, rect.size.y - 54)
			buttons[i].size = Vector2(rect.size.x - 8, 48)
	queue_redraw()

func _box(rect: Rect2, color: Color, radius := 8.0) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(int(radius))
	draw_style_box(style, rect)

func _draw() -> void:
	_box(Rect2(Vector2.ZERO, size), Color("#c9b59c"), 22)
	for i in range(rooms.size()):
		var r := rooms[i]
		_box(r, [Color("#eee1d1"), Color("#e4e9df"), Color("#e4eadc"), Color("#edddcf")][i], 13)
		var floor_y := r.position.y + r.size.y * 0.54
		_box(Rect2(r.position.x, floor_y, r.size.x, r.size.y * .46), Color("#dfbf96"), 8)
		for line in range(5):
			var y := floor_y + line * r.size.y * .09
			draw_line(Vector2(r.position.x + 3,y), Vector2(r.end.x - 3,y), Color("#c6a67f"), 1, true)
		# Wainscot, window and plant make one inhabitable room, rather than menu cards.
		draw_line(Vector2(r.position.x + 2,floor_y), Vector2(r.end.x - 2,floor_y), Color("#b59876"), 4, true)
		var window := Rect2(r.position + r.size * Vector2(.13,.08), r.size * Vector2(.35,.29))
		_box(window.grow(3), D.PAPER, 18)
		_box(window, Color("#c8dfe0") if i != 2 else Color("#f5deb0"), 14)
		draw_line(Vector2(window.get_center().x, window.position.y), Vector2(window.get_center().x,window.end.y), D.PAPER, 3, true)
		draw_line(Vector2(window.position.x,window.get_center().y),Vector2(window.end.x,window.get_center().y),D.PAPER,3,true)
		var pot := r.position + r.size * Vector2(.80,.27)
		_box(Rect2(pot,Vector2(r.size.x*.10,r.size.y*.09)),Color("#c68b73"),3)
		for leaf in range(3):
			draw_line(pot+Vector2(6,0),pot+Vector2(-4+leaf*7,-15+leaf*2),D.GREEN,3,true)
		var area := Rect2(r.position + r.size * Vector2(.12,.34), r.size * Vector2(.76,.36))
		if i == 1:
			var fitted := Rect2(area.position+Vector2(area.size.x*.15,-14),Vector2(area.size.x*.7,area.size.y+16))
			draw_texture_rect(preload("res://assets/generated/washing_machine.png"),fitted,false)
		elif i == 2:
			draw_line(area.position,Vector2(area.end.x,area.position.y),Color("#927855"),3,true)
			for x in [.05,.52]:
				var cloth := Rect2(area.position+Vector2(area.size.x*x,3),Vector2(area.size.x*.44,area.size.y*.8))
				draw_texture_rect(SHIRT,cloth,false)
				draw_line(cloth.position+Vector2(cloth.size.x*.5,-5),cloth.position+Vector2(cloth.size.x*.5,5),D.GOLD,4,true)
		else:
			_box(Rect2(area.position+Vector2(0,area.size.y*.55),Vector2(area.size.x,10)),Color("#be946b"),5)
			for x in [.07,.86]:
				_box(Rect2(area.position+Vector2(area.size.x*x,area.size.y*.55+8),Vector2(5,24)),Color("#aa845e"),2)
			if i == 0:
				draw_texture_rect(SHIRT,Rect2(area.position-Vector2(0,12),area.size*Vector2(.74,1)),false)
				draw_texture_rect(SOAP,Rect2(area.position+Vector2(area.size.x*.73,-7),area.size*Vector2(.25,.65)),false)
			else:
				for stack in range(3):
					_box(Rect2(area.position+Vector2(14,area.size.y*.5-stack*9),Vector2(area.size.x*.62,9)),[D.SAGE_LIGHT,Color("#e5b2a3"),D.PAPER][stack],4)
