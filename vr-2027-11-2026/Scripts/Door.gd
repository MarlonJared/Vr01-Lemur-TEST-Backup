extends Area3D

@export_file("*.tscn") var next_scene_path: String

func _on_body_entered(body: Node3D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		call_deferred("change_scene")

func change_scene() -> void:
	if next_scene_path.is_empty():
		push_warning("Door.gd: next_scene_path está vacío.")
		return
	get_tree().change_scene_to_file(next_scene_path)
