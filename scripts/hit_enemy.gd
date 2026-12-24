extends Area2D

@onready var tree := get_tree()
@onready var root := tree.root
var game : Node
var state_manager : Node

@export var enemy_name : String

func _ready() -> void:
	game = root.find_child("Game", true, false)
	state_manager = game.find_child("StateManager", true, false)

func _on_body_entered(body: Node2D) -> void:
	if (body.name == "Character"):
		state_manager.hit()
