class_name PersonDebugger
extends Node2D

@export var state_machine: ANTiStateMachine

func _ready() -> void:
	if not Debug.person_debugger_enabled:
		set_process(false)
		return
	
	if not state_machine:
		push_warning("PersonDebugger: No sibling StateMachine found.")


func _process(_delta: float) -> void:
	if not Debug.person_debugger_enabled:
		return
	queue_redraw()


func _draw() -> void:
	if not Debug.person_debugger_enabled or not state_machine:
		return
	
	var state_name := _get_current_state_name()
	$Label.text = state_name
	
	state_machine.current_state.debug_draw(self)


func _get_current_state_name() -> String:
	if not state_machine:
		return "NO STATE MACHINE"
	
	# Support common StateMachine patterns
	if state_machine.has_method("get_current_state_name"):
		return state_machine.get_current_state_name()
	if "current_state" in state_machine:
		var s = state_machine.current_state
		if s is String:
			return s
		if s != null and "name" in s:
			return s.name
	if "state" in state_machine:
		return str(state_machine.state)
	
	return "UNKNOWN"

func _get_current_state_node() -> Node:
	if not state_machine:
		return null
	
	if state_machine.has_method("get_current_state"):
		return state_machine.get_current_state()
	if "current_state" in state_machine:
		var s = state_machine.current_state
		if s is Node:
			return s
	
	return null
