class_name Person
extends CharacterBody2D 

@export var speed: float = 320.0
@export var turn_speed: float = 8.0          # radians/sec
@export var separation_radius: float =  .0
@export var separation_strength: float = 800.0

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D

var _desired_velocity: Vector2 = Vector2.ZERO


func turn_toward(delta: float, global_pos: Vector2) -> void:
	nav_agent.target_position = global_pos
	var next_point: Vector2 = nav_agent.get_next_path_position()
	var desired_angle: float = global_position.angle_to_point(next_point)
	rotation = lerp_angle(rotation, desired_angle, turn_speed * delta)


func move_forward(delta: float) -> void:
	var forward: Vector2 = Vector2.RIGHT.rotated(rotation) * speed
	var steer: Vector2 = _separation_force()
	_desired_velocity = forward + steer
	velocity = _desired_velocity
	move_and_slide()


# --- private ---


func _separation_force() -> Vector2:
	var force := Vector2.ZERO
	for body in get_tree().get_nodes_in_group("person"):
		if body == self:
			continue
		var diff: Vector2 = global_position - body.global_position
		var dist: float = diff.length()
		if dist < separation_radius and dist > 0.001:
			var t: float = 1.0 - (dist / separation_radius)   # 0 at edge, 1 at center
			force += diff.normalized() * (t * t) * separation_radius
	return force * separation_strength  # no delta here — velocity is in px/s
