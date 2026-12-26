extends Node

enum STATES {
	NOT_STARTED,
	DEAD,
	ALIVE
}

var state = STATES.NOT_STARTED

@export var player : Node2D
@export var plr_sprite : AnimatedSprite2D
@onready var character : CharacterBody2D = player.find_child("Character")
@export var borders : Node2D

@export var camera : Camera2D

const CAM_OFFSET := 500

var distance := 0.0
const DIST_INC := 0.2
@export var dist_teller : RichTextLabel

@export var tutorial : RichTextLabel

@export var spawn_timer : Timer
@export var double_spawn_timer : Timer

@export var reindeer : PackedScene
@export var snowflake : PackedScene
@export var candy : PackedScene
@export var enemy_bird : PackedScene

@onready var enemies := [reindeer, candy, enemy_bird, snowflake]
@export var enemy_holder : Node

var successful_auth := false

const MIN_Y_FLYING := -300
const MAX_Y_FLYING := -150

const MIN_Y_SNOW := -80
const MAX_Y_SNOW := 124

const SPAWN_OFFSET := 1500
const SCREEN_OFFSET := 300

const SPAWN_DEC := 0.001
const SPAWN2_DEC := 0.0005
const SPAWN_LOWEST_TIME := 1.0
const SPAWN2_LOWEST_TIME := 3.0

@export var end_timer : Timer
var can_restart := false

@export var death_menu : TextureRect
@export var name_text : LineEdit
@export var message_text : TextEdit

@export var bell_texture : CompressedTexture2D
@export var bear_texture : CompressedTexture2D
@export var snowglobe_texture : CompressedTexture2D

@export var selection_temp : PackedScene
@export var selected_texture : CompressedTexture2D
@export var unselected_texture : CompressedTexture2D

@onready var decorations := [bell_texture, bear_texture, snowglobe_texture]
@export var decor_container : HBoxContainer

@export var word_count : RichTextLabel

var currently_selected_decoration := 0 

@export var original_count_color : Color
@export var over_limit_count_color : Color

@export var flag : PackedScene
@export var flag_container : Node

@export var death_sound : AudioStreamPlayer
@export var start_sound : AudioStreamPlayer

func has_started() -> bool:
	return (state != STATES.NOT_STARTED)
	
func is_alive() -> bool:
	return (state == STATES.ALIVE)
	
func pick_random_enemy() -> void:
	var chosen_enemy = enemies.pick_random()
	var spawned_enemy = chosen_enemy.instantiate()
	var spawned_area = spawned_enemy.find_child("Area2D", false, true)
	
	enemy_holder.add_child(spawned_enemy)
	spawned_enemy.global_position.x = character.global_position.x + SPAWN_OFFSET
	
	if (spawned_area.enemy_name == "Bird"):
		spawned_enemy.global_position.y = randf_range(MAX_Y_FLYING, MIN_Y_FLYING)
	elif (spawned_area.enemy_name == "Snowflake"):
		spawned_enemy.global_position.y = randf_range(MIN_Y_SNOW, MAX_Y_SNOW)
	else:
		spawned_enemy.global_position.y = player.global_position.y

func get_flags() -> void:
	var db_ref = Firebase.Database.get_database_reference("gifts", {})
		
	db_ref.new_data_update.connect(new_data_update)
		
func _ready() -> void:
	Firebase.Auth.login_failed.connect(on_login_failed)
	Firebase.Auth.signup_succeeded.connect(on_login_succeeded)
	Firebase.Auth.login_anonymous()
	
	var count := 0
	
	for decor in decorations:
		var created_selection := selection_temp.instantiate()
		var item_display = created_selection.find_child("Item", true, false)
		
		if (count == 0):
			created_selection.texture_normal = selected_texture
			
		decor_container.add_child(created_selection)
		item_display.texture = decorations[count]
		count += 1
		
func new_data_update(received_info):
	var data = received_info["data"]
	
	var msg = data["message"]
	var picked_name = data["name"]
	var selection_value = data["picked"]
	var pos_x = data["x"]
	
	var new_flag = flag.instantiate()
	var flag_sprite = new_flag.find_child("Sprite2D", true, false)
	flag_container.add_child(new_flag)
	
	flag_sprite.texture = decorations[int(selection_value)]
	new_flag.global_position = Vector2(pos_x, player.global_position.y)
	
	new_flag.plr_name = picked_name
	new_flag.message = msg
	
func on_login_failed(err, msg):
	print(msg)
	
func on_login_succeeded(msg):
	print("succeeded")
	successful_auth = true
	get_flags()
	
func change_selection(new_selection):
	var selection_list := decor_container.get_children()
	var pos := selection_list.find(new_selection)
	
	if (pos != -1 && pos != currently_selected_decoration):
		selection_list[currently_selected_decoration].texture_normal = unselected_texture
		currently_selected_decoration = pos
	
func check_if_off_screen():
	for enemy in enemy_holder.get_children():
		if (enemy.global_position.x < character.global_position.x - SCREEN_OFFSET):
			enemy_holder.remove_child(enemy)
			enemy.queue_free()
	
func _process(delta):
	if (Input.is_action_just_pressed("click")):
		if (!has_started()):
			start_sound.play()
			state = STATES.ALIVE
			player.start_moving()
			
			tutorial.visible = false
			dist_teller.visible = true
			spawn_timer.start()
			double_spawn_timer.start()
		elif (is_alive()):
			player.jump()	

	if (is_alive()):
		borders.global_position.x = character.global_position.x 
		camera.global_position.x = character.global_position.x + CAM_OFFSET
		
		distance += DIST_INC * delta
		dist_teller.text = str(snapped(distance, 0.01)) + " miles"
	
	check_if_off_screen()
	
	if (is_alive() && spawn_timer.wait_time > SPAWN_LOWEST_TIME):
		spawn_timer.wait_time -= SPAWN_DEC * delta
		
		if (spawn_timer.wait_time <= SPAWN_LOWEST_TIME):
			spawn_timer.wait_time = SPAWN_LOWEST_TIME
			
	if (is_alive() && double_spawn_timer.wait_time > SPAWN2_LOWEST_TIME):
		double_spawn_timer.wait_time -= SPAWN2_DEC * delta
		
		if (double_spawn_timer.wait_time <= SPAWN2_LOWEST_TIME):
			double_spawn_timer.wait_time = SPAWN2_LOWEST_TIME
	
func hit() -> void:
	if (state != STATES.DEAD):
		state = STATES.DEAD
		player.end_moving()
		
		end_timer.start()
		
		var tween = get_tree().create_tween()
		tween.tween_property(death_menu, "global_position", Vector2(death_menu.global_position.x, 228.0), 0.4)
		death_sound.play()
	
func _on_spawn_timeout() -> void:
	if (is_alive()):
		pick_random_enemy()
		spawn_timer.start()

func _on_ended_timeout() -> void:
	can_restart = true

func _on_skip_button_down() -> void:
	if (can_restart):	
		get_tree().reload_current_scene()

func _on_enter_button_down() -> void:
	if (successful_auth):
		print("updated all")
		var db_ref = Firebase.Database.get_database_reference("gifts", {})
		
		var entered_name := name_text.text
		var entered_message := message_text.text
		
		if (entered_message.length() > 0 && entered_name.length() > 0):
			if (entered_message.length() > 200):
				entered_message = entered_message.left(200 - entered_message.length())
				
			db_ref.push({'name': entered_name,'message': entered_message,'picked': currently_selected_decoration,'x': character.global_position.x}) 
			
	if (can_restart):	
		get_tree().reload_current_scene()
			
func _on_message_entry_text_changed() -> void:
	var message_length := message_text.text.length()
	word_count.text = str(message_length) + "/200"
	
	if (message_length > 200):
		word_count.add_theme_color_override("default_color", over_limit_count_color) 
	else:
		word_count.add_theme_color_override("default_color", original_count_color) 


func _on_double_spawn_timeout() -> void:
	if (is_alive()):
		pick_random_enemy()
		double_spawn_timer.start()
