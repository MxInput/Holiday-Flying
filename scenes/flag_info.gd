extends Node2D

var plr_name : String
var message : String

@onready var tree := get_tree()
@onready var root := tree.root
var game : Node
var display : TextureRect

func _ready() -> void:
	game = root.find_child("Game", true, false)
	display = game.find_child("MessageDisplay", true, false)
	
func _on_area_2d_mouse_entered() -> void:
	display.visible = true
	display.global_position.x = self.global_position.x 
	display.global_position.y = self.global_position.y - 100

func _on_area_2d_mouse_exited() -> void:
	print(display.currently_selected)
	if (display.currently_selected == self):
		display.visible = false
		display.currently_selected = null
