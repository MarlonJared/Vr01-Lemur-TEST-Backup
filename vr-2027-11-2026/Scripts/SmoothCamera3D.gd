extends Camera3D

@export_category("Configuración de Cámara")
@export var camera_anchor: Node3D
@export var target: Node3D

@export var distance: float = 6.0
@export var height: float = 4.5

@export var follow_smoothness: float = 6.0
@export var rotation_smoothness: float = 5.0
@export var reverse_rotation_speed: float = 1.2

@export_category("Antiobstáculos")
@export var min_distance: float = 2.0
@export_flags_3d_physics var obstacle_mask: int = 1

@export_category("Orientación")
@export var up_smoothness: float = 4.0

var current_cam_pos: Vector3 = Vector3.ZERO
var current_back_dir: Vector3 = Vector3.BACK
var current_up_vec: Vector3 = Vector3.UP

var last_anchor_pos: Vector3 = Vector3.ZERO


func _ready() -> void:

	if camera_anchor:

		last_anchor_pos = camera_anchor.global_position

		current_up_vec = Vector3.UP

		current_back_dir = Vector3.BACK

		global_position = (
			camera_anchor.global_position
			+ current_back_dir * distance
			+ current_up_vec * height
		)

		current_cam_pos = global_position


func _physics_process(delta: float) -> void:

	if not camera_anchor:
		return

	var anchor_pos = camera_anchor.global_position

	# =====================================
	# 1. OBTENER GRAVEDAD DEL PERSONAJE
	# =====================================

	var target_normal = Vector3.UP

	if target and "current_normal" in target:

		target_normal = target.get("current_normal")

	elif "current_normal" in camera_anchor:

		target_normal = camera_anchor.get("current_normal")

	if target_normal.length_squared() < 0.001:
		target_normal = Vector3.UP

	target_normal = target_normal.normalized()

	# Interpolación segura de orientación.

	current_up_vec = safe_direction_lerp(
		current_up_vec,
		target_normal,
		up_smoothness * delta
	)

	# =====================================
	# 2. DETECTAR MOVIMIENTO
	# =====================================

	var input_dir = Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
		"ui_down"
	)

	var is_reversing = input_dir.y > 0.1

	var movement_vector = anchor_pos - last_anchor_pos

	var horizontal_velocity = movement_vector.slide(current_up_vec)

	if horizontal_velocity.length_squared() > 0.0001:

		var travel_dir = horizontal_velocity.normalized()

		var desired_back = -travel_dir

		desired_back = desired_back.slide(current_up_vec)

		if desired_back.length_squared() > 0.0001:

			desired_back = desired_back.normalized()

			var rotation_speed = rotation_smoothness

			if is_reversing:
				rotation_speed = reverse_rotation_speed

			current_back_dir = safe_direction_lerp(
				current_back_dir,
				desired_back,
				rotation_speed * delta
			)

	# Mantener la cámara perpendicular a la gravedad.

	current_back_dir = current_back_dir.slide(current_up_vec)

	if current_back_dir.length_squared() < 0.001:

		current_back_dir = Vector3.BACK.slide(current_up_vec)

	if current_back_dir.length_squared() < 0.001:

		current_back_dir = Vector3.RIGHT.slide(current_up_vec)

	current_back_dir = current_back_dir.normalized()

	last_anchor_pos = anchor_pos

	# =====================================
	# 3. POSICIÓN IDEAL
	# =====================================

	var desired_cam_pos = (
		anchor_pos
		+ current_back_dir * distance
		+ current_up_vec * height
	)

	# =====================================
	# 4. ANTIÓBSTACULOS
	# =====================================

	var space_state = get_world_3d().direct_space_state

	var ray_origin = anchor_pos + current_up_vec * 0.5

	var query = PhysicsRayQueryParameters3D.create(
		ray_origin,
		desired_cam_pos,
		obstacle_mask
	)

	if target is CollisionObject3D:

		query.exclude = [target.get_rid()]

	var result = space_state.intersect_ray(query)

	if not result.is_empty():

		var hit_pos: Vector3 = result["position"]

		var escape_dir = ray_origin - hit_pos

		if escape_dir.length_squared() > 0.001:

			desired_cam_pos = (
				hit_pos
				+ escape_dir.normalized() * 0.5
			)

	# Mantener distancia mínima.

	if desired_cam_pos.distance_to(anchor_pos) < min_distance:

		desired_cam_pos = (
			anchor_pos
			+ current_back_dir * min_distance
			+ current_up_vec * (height * 0.5)
		)

	# =====================================
	# 5. SEGUIMIENTO SUAVE
	# =====================================

	current_cam_pos = current_cam_pos.lerp(
		desired_cam_pos,
		clamp(follow_smoothness * delta, 0.0, 1.0)
	)

	global_position = current_cam_pos

	# =====================================
	# 6. ORIENTACIÓN DE CÁMARA
	# =====================================

	var look_target = anchor_pos + current_up_vec * 0.8

	var look_direction = look_target - global_position

	if look_direction.length_squared() > 0.001:

		var forward = look_direction.normalized()

		var right = forward.cross(current_up_vec)

		if right.length_squared() > 0.001:

			right = right.normalized()

			var corrected_up = right.cross(forward).normalized()

			var target_basis = Basis(
				right,
				corrected_up,
				-forward
			).orthonormalized()

			global_transform.basis = global_transform.basis.slerp(
				target_basis,
				clamp(rotation_smoothness * delta, 0.0, 1.0)
			).orthonormalized()


# =====================================
# INTERPOLACIÓN SEGURA
# =====================================

func safe_direction_lerp(
	from: Vector3,
	to: Vector3,
	weight: float
) -> Vector3:

	if from.length_squared() < 0.001:
		return to.normalized()

	if to.length_squared() < 0.001:
		return from.normalized()

	from = from.normalized()
	to = to.normalized()

	var result = from.lerp(
		to,
		clamp(weight, 0.0, 1.0)
	)

	if result.length_squared() < 0.001:

		return to

	return result.normalized()
