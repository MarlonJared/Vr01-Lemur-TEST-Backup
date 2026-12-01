extends Marker3D

@export var target: Node3D # Arrastra aquí a tu CharacterBody3D (el lémur)
@export var follow_speed: float = 12.0

var current_normal: Vector3 = Vector3.UP

func _physics_process(delta: float) -> void:
	if not target:
		return
	
	# Sigue suavemente la posición del lémur ignorando sus rotaciones para evitar tirones
	global_position = global_position.lerp(target.global_position, follow_speed * delta)
	
	# Heredamos la normal oficial del Raycast del lémur para pasársela a la cámara
	if "current_normal" in target:
		current_normal = target.current_normal
	elif target.has_method("get_current_normal"):
		current_normal = target.get_current_normal()
