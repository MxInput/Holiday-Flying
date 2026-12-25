extends Node2D

var plr_name : String
var message : String

@onready var tree := get_tree()
@onready var root := tree.root
var game : Node
var display : TextureRect
var message_display : RichTextLabel
var name_display : RichTextLabel

func _ready() -> void:
	game = root.find_child("Game", true, false)
	display = game.find_child("MessageDisplay", true, false)
	message_display = display.find_child("Message", true, false)
	name_display = display.find_child("Name", true, false)
	
func _on_area_2d_mouse_entered() -> void:
	display.visible = true
	display.global_position.x = self.global_position.x - display.size.x/2
	display.global_position.y = self.global_position.y - 500
	display.currently_selected = self
	name_display.text = plr_name
	message_display.text = message

func _on_area_2d_mouse_exited() -> void:
	if (display.currently_selected == self):
		display.visible = false
		display.currently_selected = null
