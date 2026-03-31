class_name ANTiStateMachine
extends Node

var current_state: ANTiState


func _ready():
	for child in get_children():
		child.finished.connect(change_states)
	current_state = get_child(0)
	current_state.enter()


func _process(delta) -> void:
	current_state.tick(delta)


func change_states(next_state) -> void:
	current_state = next_state
	current_state.enter()
	
