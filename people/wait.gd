extends ANTiState

@export var wait_time: float
var time_waited: float


func tick(delta) -> void:
	time_waited += delta
	if time_waited >= wait_time:
		finished.emit(next_state)
