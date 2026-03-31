extends ANTiState

var target: Node2D
@export var target_group: String
@export var offset_radius: int

func enter() -> void:
	target = _closest(get_tree().get_nodes_in_group(target_group))
	if not target:
		push_warning("No valid target found!")


func _closest(targets: Array[Node]) -> Node2D:
	var closest: Node2D = null
	var closest_dist := INF
	var d: float
	for target in targets:
		d = owner.global_position.distance_squared_to(target.global_position)
		if d < closest_dist:
			closest_dist = d
			closest = target
	return closest


func tick(delta) -> void:
	owner.turn_toward(delta, target.global_position)
	owner.move_forward(delta)
	var square_distance = target.global_position.distance_squared_to(owner.global_position)
	if  square_distance <= offset_radius * offset_radius + 10.0:
		finished.emit(next_state)


func debug_draw(drawer: Node2D) -> void:
	if not target:
		return
	var local_target := drawer.to_local(target.global_position)
	drawer.draw_line(Vector2.ZERO, local_target, Color.ORANGE, 6.0)
	drawer.draw_circle(local_target, 4.0, Color.ORANGE)
