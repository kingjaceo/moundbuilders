class_name ANTiState
extends Node

@export var next_state: ANTiState

signal finished(state: ANTiState)


func _ready():
	if not next_state:
		push_error("Missing next_state!")


func enter() -> void:
	pass


func tick(delta) -> void:
	pass


func exit() -> void:
	pass


func debug_draw(drawer: Node2D) -> void:
	pass
