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
const SPAWN_LOWEST_TIME := 1.0

@export var end_timer : Timer
var can_restart := false

@export var death_menu : TextureRect
@export var name_text : LineEdit
@export var message_text : TextEdit

@export var bell_texture : CompressedTexture2D
@export var bear_texture : CompressedTexture2D
@export var snowglobe_texture : CompressedTexture2D

@export var selection_temp : PackedScene

@onready var decorations := [bell_texture, bear_texture, snowglobe_texture]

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
	
func _ready() -> void:
	Firebase.Auth.login_failed.connect(on_login_failed)
	Firebase.Auth.signup_succeeded.connect(on_login_succeeded)
	Firebase.Auth.login_anonymous()
	
	for decor in decorations:
		var created_selection := selection_temp.instantiate()
		
	
func on_login_failed(err, msg):
	print(msg)
	
func on_login_succeeded(msg):
	print("succeeded")
	successful_auth = true
	
func check_if_off_screen():
	for enemy in enemy_holder.get_children():
		if (enemy.global_position.x < character.global_position.x - SCREEN_OFFSET):
			enemy_holder.remove_child(enemy)
			enemy.queue_free()
	
func _process(delta):
	if (Input.is_action_just_pressed("click")):
		if (!has_started()):
			state = STATES.ALIVE
			player.start_moving()
			
			tutorial.visible = false
			dist_teller.visible = true
			spawn_timer.start()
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
	
func hit() -> void:
	if (state != STATES.DEAD):
		state = STATES.DEAD
		player.end_moving()
		
		end_timer.start()
		
		var tween = get_tree().create_tween()
		tween.tween_property(death_menu, "global_position", Vector2(death_menu.global_position.x, 228.0), 0.4)
	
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
			db_ref.push({'name': entered_name,'message': entered_message,'picked': 2,'x': character.global_position.x}) 
			
	if (can_restart):	
		get_tree().reload_current_scene()
			
