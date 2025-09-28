extends Area2D

@export var next_level_scene: String

func _on_body_entered(body):
	if body is CharacterBody2D:
		body.on_portal_entered()
		get_tree().change_scene_to_file(next_level_scene)

# Recuerda conectar la señal "body_entered" del Area2D al método _on_body_entered
