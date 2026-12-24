extends Sprite2D

const ROTATION := 15

func _process(delta: float) -> void:
	rotate(ROTATION * delta)
