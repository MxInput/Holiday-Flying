extends Node2D

@export var character : CharacterBody2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func start_moving():
	rb.linear_velocity.x = 50

func _process(delta: float) -> void:
	print(rb.linear_velocity)
