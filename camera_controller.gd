## Camera2DController.gd
## Attach to a Camera2D node.
## Smooth pan (WASD / Arrow Keys), zoom in/out (scroll wheel or Q/E),
## and optional edge-pan when the mouse is near the screen border.

extends Camera2D

@export_group("Pan")
@export var pan_speed: float = 400.0        ## Base movement speed in pixels/sec
@export var pan_smoothing: float = 8.0      ## Higher = snappier (lerp factor)
@export var edge_pan: bool = false          ## Enable mouse-edge panning
@export var edge_margin: float = 32.0       ## Pixels from edge that trigger pan
@export var edge_speed_scale: float = 0.75  ## Edge pan speed relative to pan_speed

@export_group("Zoom")
@export var zoom_step: float = 0.1          ## Amount zoomed per scroll tick
@export var zoom_min: float = 0.25          ## Maximum zoom-out (small value = far)
@export var zoom_max: float = 4.0           ## Maximum zoom-in
@export var zoom_smoothing: float = 8.0     ## Higher = snappier zoom lerp
@export var zoom_speed_key: float = 1.0     ## Zoom speed when using Q/E keys

@export_group("Limits")
@export var use_limits: bool = false
@export var limit_left_val: float   = -2000.0
@export var limit_right_val: float  =  2000.0
@export var limit_top_val: float    = -2000.0
@export var limit_bottom_val: float =  2000.0

var _target_position: Vector2
var _target_zoom: Vector2

func _ready() -> void:
	_target_position = global_position
	_target_zoom = zoom


func _process(delta: float) -> void:
	_handle_pan_input(delta)
	_handle_zoom_input(delta)
	_apply_smooth(delta)


func _handle_pan_input(delta: float) -> void:
	var dir := Vector2.ZERO

	# WASD / Arrow keys
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		dir.x += 1.0
	if Input.is_action_pressed("ui_left")  or Input.is_key_pressed(KEY_A):
		dir.x -= 1.0
	if Input.is_action_pressed("ui_down")  or Input.is_key_pressed(KEY_S):
		dir.y += 1.0
	if Input.is_action_pressed("ui_up")    or Input.is_key_pressed(KEY_W):
		dir.y -= 1.0

	# Edge panning
	if edge_pan and dir == Vector2.ZERO:
		var mouse := get_viewport().get_mouse_position()
		var vsize := Vector2(get_viewport().get_visible_rect().size)
		if mouse.x < edge_margin:
			dir.x -= 1.0
		elif mouse.x > vsize.x - edge_margin:
			dir.x += 1.0
		if mouse.y < edge_margin:
			dir.y -= 1.0
		elif mouse.y > vsize.y - edge_margin:
			dir.y += 1.0
		dir *= edge_speed_scale

	if dir != Vector2.ZERO:
		# Scale pan speed inversely with zoom so it feels consistent at any zoom level
		var effective_speed := pan_speed / zoom.x
		_target_position += dir.normalized() * effective_speed * delta

	# Clamp to limits
	if use_limits:
		_target_position.x = clampf(_target_position.x, limit_left_val,  limit_right_val)
		_target_position.y = clampf(_target_position.y, limit_top_val,   limit_bottom_val)


func _handle_zoom_input(delta: float) -> void:
	var z := _target_zoom.x

	# Scroll wheel
	if Input.is_action_just_released("scroll_up"):
		z += zoom_step
	if Input.is_action_just_released("scroll_down"):
		z -= zoom_step

	# Q / E keys (held)
	if Input.is_key_pressed(KEY_E):
		z += zoom_speed_key * delta
	if Input.is_key_pressed(KEY_Q):
		z -= zoom_speed_key * delta

	z = clampf(z, zoom_min, zoom_max)
	_target_zoom = Vector2(z, z)


func _apply_smooth(delta: float) -> void:
	global_position = global_position.lerp(_target_position, pan_smoothing  * delta)
	zoom             = zoom.lerp(_target_zoom,                zoom_smoothing * delta)


## Instantly snap camera to a world position (no smoothing).
func snap_to(world_pos: Vector2) -> void:
	_target_position = world_pos
	global_position  = world_pos

## Smoothly move camera to a world position.
func move_to(world_pos: Vector2) -> void:
	_target_position = world_pos

## Reset zoom to 1:1.
func reset_zoom() -> void:
	_target_zoom = Vector2.ONE
