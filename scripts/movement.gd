extends Node2D

@export var state_manager : Node

@export var character : CharacterBody2D
@export var sprite : AnimatedSprite2D

@export var unground_timer : Timer

const GRAVITY := 1500
const JUMP_STRENGTH := 500
const WALK_SPEED := 200

var grounded := true

@export var dust : GPUParticles2D

@export var flap_sound : AudioStreamPlayer

func start_moving():
	character.velocity.x = WALK_SPEED
	sprite.play("walk")
	
func end_moving():
	character.velocity = Vector2.ZERO
	sprite.play("death")

func jump():
	character.velocity.y -= JUMP_STRENGTH
	dust.emitting = true 
	
	if (grounded):
		sprite.play("grounded")
		unground_timer.start()
		grounded = false
	else:
		if (sprite.animation != "jump"):
			sprite.play("jump")
			
	if (!flap_sound.playing):
		flap_sound.play()
	
func _process(delta: float) -> void:
	character.velocity.y += GRAVITY * delta
	character.move_and_slide()
	
	if (state_manager.is_alive()):
		for i in character.get_slide_collision_count():
			var collision := character.get_slide_collision(i)
			
			if (collision.get_collider().get_parent().name == "Ground"):
				grounded = true
				dust.emitting = true 
				
				if (sprite.animation != "walk"):
					sprite.play("walk")

func _on_unground_timeout() -> void:
	if (state_manager.is_alive()):
		sprite.play("jump")
