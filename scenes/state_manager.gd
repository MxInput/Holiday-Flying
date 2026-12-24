extends Node

enum STATES {
	NOT_STARTED,
	DEAD,
	ALIVE
}

var state = STATES.NOT_STARTED

@export var player : Node2D

func has_started() -> bool:
	return (state != STATES.NOT_STARTED)
	
func is_alive() -> bool:
	return (state != STATES.ALIVE)
	
func _process(_delta):
	if (Input.is_action_just_pressed("click")):
		if (!has_started()):
			state = STATES.ALIVE
			player.start_moving()
			
