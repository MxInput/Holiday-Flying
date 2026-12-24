extends TextureButton

func _on_button_down() -> void:
	var h_container := get_parent()
	var scroll_container := h_container.get_parent()
	var death_container := scroll_container.get_parent()
	var canvas := death_container.get_parent()
	var main := canvas.get_parent()
	
	var state_manager := main.find_child("StateManager")
	
	texture_normal = state_manager.selected_texture
	state_manager.change_selection(self)
