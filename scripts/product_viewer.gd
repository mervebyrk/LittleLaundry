class_name ProductViewer
extends SubViewportContainer

# One isolated 3D world per inspected product; cards use cheap static thumbnails.
var model_bounds := AABB()
var _viewport: SubViewport
var _camera: Camera3D
var _orbit: Node3D
var _pitch := 0.0
var _yaw := 0.0
var _dragging := false
var _touch_index := -1
var _pending_path := ""
var _normalized_size := Vector3.ONE

func _ready() -> void:
	if not _pending_path.is_empty():
		setup(_pending_path)
func setup(path: String) -> bool:
	if not ResourceLoader.exists(path):
		return false
	if not is_inside_tree():
		_pending_path = path
		return true
	_pending_path = ""
	var packed := ResourceLoader.load(path, "PackedScene") as PackedScene
	if packed == null:
		return false
	if _viewport != null:
		remove_child(_viewport)
		_viewport.queue_free()
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(0, 220)
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.transparent_bg = true
	_viewport.msaa_3d = Viewport.MSAA_2X
	_viewport.size = Vector2i(384, 384)
	_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(_viewport)
	var world := Node3D.new()
	_viewport.add_child(world)
	var environment := WorldEnvironment.new()
	var settings := Environment.new()
	settings.background_mode = Environment.BG_COLOR
	settings.background_color = Color.TRANSPARENT
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color(1.0, 0.96, 0.88)
	settings.ambient_light_energy = 0.5
	settings.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.environment = settings
	world.add_child(environment)
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.near = 0.01
	_camera.far = 20.0
	world.add_child(_camera)
	# Keep the camera independent from the imported asset.  Review GLBs have
	# different authored axes and tiny real-world dimensions.
	_camera.position = Vector3(0, 0.08, 3.0)
	_camera.look_at(Vector3(0, 0.08, 0), Vector3.UP)
	_camera.current = true
	for spec in [Vector3(-35, -25, 0), Vector3(-20, 145, 0)]:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = spec
		light.light_energy = 0.55 if spec.y < 0 else 0.15
		world.add_child(light)
	_orbit = Node3D.new()
	world.add_child(_orbit)
	var normalized := Node3D.new()
	_orbit.add_child(normalized)
	var model := packed.instantiate() as Node3D
	if model == null:
		return false
	normalized.add_child(model)
	var bounds: Array[AABB] = []
	_collect_bounds(model, Transform3D.IDENTITY, bounds)
	if bounds.is_empty():
		return false
	model_bounds = bounds[0]
	for bound in bounds.slice(1):
		model_bounds = model_bounds.merge(bound)
	var longest := maxf(model_bounds.size.x, maxf(model_bounds.size.y, model_bounds.size.z))
	# Normalize from the actual mesh bounds; never use a guessed per-product
	# scale. This keeps every approved package centered and readable.
	var factor := 1.0 / maxf(longest, 0.001)
	_normalized_size = model_bounds.size * factor
	normalized.scale = Vector3.ONE * factor
	normalized.position = -model_bounds.get_center() * factor
	_pitch = 0.0
	_yaw = 0.0
	if not resized.is_connected(_refresh):
		resized.connect(_refresh)
	_refresh.call_deferred()
	return true

func _collect_bounds(node: Node, parent_transform: Transform3D, bounds: Array[AABB]) -> void:
	var current := parent_transform
	if node is Node3D:
		current = parent_transform * node.transform
	if node is MeshInstance3D and node.mesh != null:
		bounds.append(current * node.get_aabb())
	for child in node.get_children():
		_collect_bounds(child, current, bounds)

func _refresh() -> void:
	if _viewport == null:
		return
	# Fit the normalized bounding sphere in both narrow and wide panels.
	var panel_size := Vector2(maxf(size.x, 1.0), maxf(size.y, 1.0))
	var aspect := panel_size.x / panel_size.y
	var rotated := Transform3D(_orbit.basis, Vector3.ZERO) * AABB(-_normalized_size * 0.5, _normalized_size)
	_camera.size = maxf(0.5, maxf(rotated.size.y, rotated.size.x / aspect) * 1.34)
	_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE

func rotate_product(delta: Vector2) -> void:
	if _orbit == null:
		return
	_yaw += delta.x * 0.012
	_pitch = clampf(_pitch + delta.y * 0.008, -0.6, 0.6)
	_orbit.rotation = Vector3(_pitch, _yaw, 0)
	_refresh()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		accept_event()
	elif event is InputEventMouseMotion and _dragging:
		rotate_product(event.relative)
		accept_event()
	elif event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
		accept_event()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		rotate_product(event.relative)
		accept_event()
