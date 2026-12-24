extends Node

enum STATES {
	NOT_STARTED,
	DEAD,
	ALIVE
}

var state = STATES.NOT_STARTED

@export var player : Node2D
@onready var character : CharacterBody2D = player.find_child("Character")
@export var borders : Node2D

@export var camera : Camera2D

const CAM_OFFSET := 500

var distance := 0.0
const DIST_INC := 0.2
@export var dist_teller : RichTextLabel

@export var tutorial : RichTextLabel

func has_started() -> bool:
	return (state != STATES.NOT_STARTED)
	
func is_alive() -> bool:
	return (state == STATES.ALIVE)
	
func _process(delta):
	if (Input.is_action_just_pressed("click")):
		if (!has_started()):
			state = STATES.ALIVE
			player.start_moving()
			
			tutorial.visible = false
			dist_teller.visible = true
		elif (is_alive()):
			player.jump()
			
	if (is_alive()):
		borders.global_position.x = character.global_position.x 
		camera.global_position.x = character.global_position.x + CAM_OFFSET
		
		distance += DIST_INC * delta
		dist_teller.text = str(snapped(distance, 0.01)) + " miles"
	
