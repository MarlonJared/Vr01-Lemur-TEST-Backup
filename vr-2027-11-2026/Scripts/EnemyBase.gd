extends CharacterBody3D
class_name EnemyBase

signal state_changed(old_state: StringName, new_state: StringName)
signal grabbed_by_player(player: Node3D)
signal launched_by_player(mode: StringName, direction: Vector3, speed: float)
signal knockback_applied(direction: Vector3, force: float)

enum EnemyState {
	PATROL,
	CHASE,
	STUNNED,
	HELD,
	THROWN,
	DYING_FALL
}

@export_category("Área y Patrulla")
@export var caminable_arbol: Node3D
@export var patrol_points: Array[Node3D] = []
@export var patrol_area_center: Vector3 = Vector3.ZERO
@export var patrol_area_radius: float = 5.0
@export var point_reach_threshold: float = 0.65
@export var wait_at_point_time: float = 1.0

@export_category("Persecución y Velocidades")
@export var aggro_distance: float = 9.0
@export var patrol_speed: float = 2.6
@export var chase_speed: float = 4.6
@export var acceleration: float = 10.0
@export var rotation_speed: float = 14.0
@export var invert_forward: bool = true

@export_category("Gravedad y Superficies del Árbol")
@export var gravity_strength: float = 28.0
@export var attraction_strength: float = 26.0
@export var surface_stick_pull_speed: float = 5.0
@export var probe_distance: float = 3.2
@export var ground_distance: float = 0.30
@export var attraction_distance: float = 3.2
@export var normal_smoothing: float = 16.0
@export var under_branch_threshold: float = -0.15  # Debajo de rama
@export var vertical_wall_threshold: float = 0.45   # Encima / bien ubicado; entre ambos = pared vertical / tronco
@export_flags_3d_physics var tree_collision_mask: int = 1

@export_category("Knockback, 2s Stun y Caída de Muerte (4s)")
@export var stun_duration: float = 2.0
@export var fall_death_duration: float = 4.0
@export var dead_action_lock_time: float = 4.0
@export var knockback_force: float = 18.0
@export var knockback_pop_up: float = 4.0
@export var knockback_damping: float = 8.0
@export var wall_fall_hop_up: float = 3.2            # Mini brinquito vertical al caer desde pared/tronco o fin de lanzamiento
@export var wall_fall_push_out: float = 4.5          # Separación lateral/frontal de la pared/tronco
@export var wall_fall_tangent_speed: float = 3.5     # Impulso tangencial al despegarse
@export var death_fall_bounce: float = 0.45          # Efecto de rebote mientras muere y cae
@export var front_contact_damage: int = 1
@export var player_damage_cooldown: float = 1.0
@export var top_ride_dot_threshold: float = 0.55
@export var max_thrown_time: float = 1.4             # Duración de la trayectoria de lanzamiento antes de resolver
@export var anim_patrol: StringName = &"walk"
@export var anim_chase: StringName = &"run"
@export var anim_stunned: StringName = &"stun_ball"

@export_category("Consola y Debug")
@export var debug_console: bool = true
@export var debug_interval: float = 0.75

@onready var top_ride_area: Area3D = get_node_or_null("TopRideArea")

var state: EnemyState = EnemyState.PATROL
var current_normal: Vector3 = Vector3.UP
var target_normal: Vector3 = Vector3.UP
var is_grounded: bool = false
var surface_detected: bool = false
var nearest_surface_point: Vector3 = Vector3.ZERO
var nearest_surface_normal: Vector3 = Vector3.UP
var nearest_surface_distance: float = INF
var is_rolled_stun_pose: bool = false
var is_dead_falling: bool = false

var _patrol_index: int = 0
var _patrol_target_pos: Vector3 = Vector3.ZERO
var _wait_timer: float = 0.0
var _stun_timer: float = 0.0
var _fall_destroy_timer: float = 0.0
var _dead_lock_timer: float = 0.0
var _thrown_timer: float = 0.0
var _damage_cooldown_timer: float = 0.0
var _debug_timer: float = 0.0
var _holder_player: Node3D = null
var _move_dir: Vector3 = Vector3.FORWARD
var _knockback_vel: Vector3 = Vector3.ZERO
var _pending_fall_after_stun: bool = false
var _was_vertical_wall_hit: bool = false
var _hit_case_label: String = ""


func _ready() -> void:
	add_to_group("enemies")
	if patrol_area_center == Vector3.ZERO:
		patrol_area_center = global_position

	if top_ride_area != null:
		top_ride_area.body_entered.connect(_on_top_area_body_entered)
		top_ride_area.body_exited.connect(_on_top_area_body_exited)

	_pick_next_patrol_target()
	_log("Listo en %s | Stun=%.1fs | Caída/Borrado=%.1fs | KB=%.1f" % [
		name, stun_duration, fall_death_duration, knockback_force
	])


func _physics_process(delta: float) -> void:
	if _damage_cooldown_timer > 0.0:
		_damage_cooldown_timer -= delta

	if is_dead_falling or state == EnemyState.DYING_FALL:
		is_dead_falling = true
		is_rolled_stun_pose = true
		_process_dying_fall(delta)
		_process_debug(delta)
		return

	match state:
		EnemyState.HELD:
			is_rolled_stun_pose = true
			_process_held(delta)
			_process_debug(delta)
			return
		EnemyState.STUNNED:
			is_rolled_stun_pose = true
			_process_stunned(delta)
			_process_debug(delta)
			return
		EnemyState.THROWN:
			is_rolled_stun_pose = true
			_process_thrown(delta)
			_process_debug(delta)
			return

	is_rolled_stun_pose = false
	_detect_surfaces()
	_update_normal(delta)
	up_direction = current_normal

	var player := _find_player()
	if player != null and _can_chase_player(player):
		if state != EnemyState.CHASE:
			_set_state(EnemyState.CHASE, "Jugador dentro de rango (%.1fm)" % aggro_distance)
		_process_chase(delta, player)
	else:
		if state != EnemyState.PATROL:
			_set_state(EnemyState.PATROL, "Jugador fuera de rango o no visible")
		_process_patrol(delta)

	_apply_surface_gravity(delta)
	move_and_slide()
	_snap_to_surface_if_needed(delta)
	_apply_rotation(delta)
	_check_player_contact(player)
	_process_debug(delta)


func get_desired_anim_state() -> StringName:
	match state:
		EnemyState.STUNNED, EnemyState.HELD, EnemyState.THROWN, EnemyState.DYING_FALL:
			return anim_stunned
		EnemyState.CHASE:
			return anim_chase
		_:
			return anim_patrol


func _set_state(new_state: EnemyState, reason: String = "") -> void:
	if is_dead_falling and new_state != EnemyState.DYING_FALL:
		return
	if state == new_state:
		return
	var old_state := state
	state = new_state
	is_rolled_stun_pose = (
		new_state == EnemyState.STUNNED
		or new_state == EnemyState.HELD
		or new_state == EnemyState.THROWN
		or new_state == EnemyState.DYING_FALL
	)
	state_changed.emit(_state_name(old_state), _state_name(new_state))
	var extra := (" | " + reason) if reason != "" else ""
	_log("ESTADO: %s -> %s (anim=%s)%s" % [_state_name(old_state), _state_name(new_state), get_desired_anim_state(), extra])


func _state_name(s: EnemyState) -> StringName:
	match s:
		EnemyState.PATROL: return &"VIVO_PATRULLA"
		EnemyState.CHASE: return &"VIVO_PERSIGUIENDO"
		EnemyState.STUNNED: return &"STUNEADO_2S"
		EnemyState.HELD: return &"AGARRADO_BOLITA"
		EnemyState.THROWN: return &"LANZADO_BOLITA"
		EnemyState.DYING_FALL: return &"MUERTO_CAYENDO_4S"
	return &"DESCONOCIDO"


# ==========================================
# PATRULLA Y PERSECUCIÓN
# ==========================================

func _pick_next_patrol_target() -> void:
	if patrol_points.size() > 0:
		var node := patrol_points[_patrol_index % patrol_points.size()]
		if is_instance_valid(node):
			_patrol_target_pos = node.global_position
		_patrol_index = (_patrol_index + 1) % patrol_points.size()
	else:
		var angle := randf() * TAU
		var dist := randf_range(1.0, maxf(1.0, patrol_area_radius))
		var offset := Vector3(cos(angle) * dist, 0.0, sin(angle) * dist)
		_patrol_target_pos = patrol_area_center + offset


func _process_patrol(delta: float) -> void:
	if _wait_timer > 0.0:
		_wait_timer -= delta
		var v_horiz := velocity.slide(current_normal).lerp(Vector3.ZERO, clampf(acceleration * delta, 0.0, 1.0))
		velocity = v_horiz + velocity.project(current_normal)
		return

	var to_target := (_patrol_target_pos - global_position).slide(current_normal)
	if to_target.length() <= point_reach_threshold:
		_wait_timer = wait_at_point_time
		_pick_next_patrol_target()
		return

	if to_target.length_squared() > 0.0001:
		_move_dir = to_target.normalized()
	_accelerate_tangential(_move_dir * patrol_speed, delta)


func _process_chase(delta: float, player: Node3D) -> void:
	var to_player := (player.global_position - global_position).slide(current_normal)
	if to_player.length_squared() > 0.0001:
		_move_dir = to_player.normalized()
	_accelerate_tangential(_move_dir * chase_speed, delta)


func _accelerate_tangential(desired_horiz_vel: Vector3, delta: float) -> void:
	var current_h := velocity.slide(current_normal)
	var next_h := current_h.lerp(desired_horiz_vel, clampf(acceleration * delta, 0.0, 1.0))
	velocity = next_h + velocity.project(current_normal)


func _can_chase_player(player: Node3D) -> bool:
	if is_dead_falling or state == EnemyState.DYING_FALL:
		return false
	if player.get("is_dead") == true:
		return false
	return global_position.distance_to(player.global_position) <= aggro_distance


func _find_player() -> Node3D:
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0 and players[0] is Node3D:
		return players[0] as Node3D
	if get_tree().current_scene != null:
		for child in get_tree().current_scene.get_children():
			if child is CharacterBody3D and child.has_method("modify_health"):
				return child as Node3D
	return null


# ==========================================
# DAÑO FRONTAL, ENCIMA, GOLPE DE COLA Y CASOS 1 / 2 / 3
# ==========================================

func _is_player_on_top(player: Node3D) -> bool:
	var to_player := player.global_position - global_position
	if to_player.length_squared() < 0.0001:
		return false
	var dir_to_player := to_player.normalized()
	var height_diff := to_player.dot(current_normal)
	return height_diff > 0.15 and dir_to_player.dot(current_normal) >= top_ride_dot_threshold


func _check_player_contact(player: Node3D) -> void:
	if is_dead_falling or state == EnemyState.DYING_FALL:
		return
	if player == null or (state != EnemyState.PATROL and state != EnemyState.CHASE):
		return

	var dist := global_position.distance_to(player.global_position)
	if dist > 1.65:
		return

	if _try_hit_by_player_tail(player):
		return

	if _is_player_on_top(player):
		_log("Jugador ENCIMA de %s -> Sin daño. Puede encaramarse." % name)
		return

	if _damage_cooldown_timer <= 0.0 and player.has_method("modify_health"):
		_damage_cooldown_timer = player_damage_cooldown
		player.call("modify_health", -front_contact_damage)
		_log("¡Golpe frontal! %s dañó al jugador (-%d HP)." % [name, front_contact_damage])


func _try_hit_by_player_tail(player: Node3D) -> bool:
	var can_deal: bool = bool(player.get("can_deal_attack_damage"))
	if not can_deal:
		return false
	if global_position.distance_to(player.global_position) <= 2.6:
		var hit_dir := global_position - player.global_position
		if hit_dir.length_squared() < 0.0001:
			hit_dir = -player.global_transform.basis.z
		apply_tail_stun(hit_dir.normalized(), knockback_force)
		return true
	return false


func apply_tail_stun(attack_dir: Vector3 = Vector3.ZERO, force: float = -1.0) -> void:
	if is_dead_falling or state == EnemyState.HELD or state == EnemyState.DYING_FALL:
		return

	_stun_timer = stun_duration
	var kb_mag := knockback_force if force < 0.0 else force
	var up_dot := current_normal.dot(Vector3.UP)

	var kb_dir := attack_dir.slide(current_normal)
	if kb_dir.length_squared() < 0.001:
		kb_dir = _move_dir.slide(current_normal)
	if kb_dir.length_squared() > 0.0001:
		kb_dir = kb_dir.normalized()
		_move_dir = -kb_dir
	else:
		kb_dir = Vector3.FORWARD

	_knockback_vel = kb_dir * kb_mag
	_was_vertical_wall_hit = false

	if up_dot < under_branch_threshold:
		_hit_case_label = "CASO 2 (Debajo de rama)"
		_pending_fall_after_stun = true
		velocity = _knockback_vel - current_normal * 2.0
		_set_state(EnemyState.STUNNED, "%s | KB=%.1f -> Espera %.1fs y luego cae (borra en %.1fs)" % [
			_hit_case_label, kb_mag, stun_duration, fall_death_duration
		])
	elif up_dot < vertical_wall_threshold:
		_hit_case_label = "CASO 3 (Pared vertical / tronco)"
		_pending_fall_after_stun = true
		_was_vertical_wall_hit = true
		velocity = _knockback_vel
		_set_state(EnemyState.STUNNED, "%s | KB=%.1f -> Espera %.1fs y luego brinquito tangencial + caída (borra en %.1fs)" % [
			_hit_case_label, kb_mag, stun_duration, fall_death_duration
		])
	else:
		_hit_case_label = "CASO 1 (Bien ubicado)"
		_pending_fall_after_stun = false
		velocity = _knockback_vel + current_normal * knockback_pop_up
		_set_state(EnemyState.STUNNED, "%s | KB=%.1f -> Espera %.1fs y vuelve a su camino" % [
			_hit_case_label, kb_mag, stun_duration
		])

	knockback_applied.emit(kb_dir, kb_mag)


func _process_stunned(delta: float) -> void:
	_stun_timer -= delta

	_knockback_vel = _knockback_vel.lerp(Vector3.ZERO, clampf(knockback_damping * delta, 0.0, 1.0))
	if _knockback_vel.length_squared() < 0.0025:
		_knockback_vel = Vector3.ZERO

	if not _pending_fall_after_stun:
		_detect_surfaces()
		_update_normal(delta)
		up_direction = current_normal
		_apply_surface_gravity(delta)
		velocity = _knockback_vel + velocity.project(current_normal)
		move_and_slide()
		_snap_to_surface_if_needed(delta)
		_apply_rotation(delta)
	else:
		up_direction = current_normal
		velocity = _knockback_vel + velocity.project(current_normal)
		move_and_slide()
		_apply_rotation(delta)

	if _stun_timer <= 0.0:
		_knockback_vel = Vector3.ZERO
		if _pending_fall_after_stun:
			_start_dying_fall()
		else:
			_recover_to_alive_path()


func _start_dying_fall(apply_hop: bool = true) -> void:
	_pending_fall_after_stun = false
	is_dead_falling = true
	_fall_destroy_timer = fall_death_duration
	_dead_lock_timer = maxf(dead_action_lock_time, fall_death_duration)
	surface_detected = false
	is_grounded = false

	if apply_hop:
		var wall_out := current_normal.slide(Vector3.UP)
		if wall_out.length_squared() < 0.001:
			wall_out = _move_dir.slide(Vector3.UP)
		if wall_out.length_squared() < 0.001:
			wall_out = Vector3(velocity.x, 0.0, velocity.z)
		wall_out = wall_out.normalized() if wall_out.length_squared() > 0.0001 else Vector3.FORWARD

		var tangent_lateral := Vector3.UP.cross(wall_out).normalized()
		var side_sign := 1.0 if randf() >= 0.5 else -1.0
		var hop_vel := wall_out * wall_fall_push_out + (tangent_lateral * side_sign * wall_fall_tangent_speed)
		hop_vel.y = wall_fall_hop_up
		velocity = hop_vel
		_log("%s: Brinco tangencial aplicado -> hop=%s (rebote=%.2f)" % [
			_hit_case_label, hop_vel.snapped(Vector3(0.01, 0.01, 0.01)), death_fall_bounce
		])
	else:
		velocity = Vector3(0.0, -2.5, 0.0)

	_was_vertical_wall_hit = false
	target_normal = Vector3.UP
	_set_state(EnemyState.DYING_FALL, "%s: MUERTO cayendo con gravedad normal y rebote (%.2f), se borra en %.1fs" % [
		_hit_case_label, death_fall_bounce, fall_death_duration
	])


func _process_dying_fall(delta: float) -> void:
	_fall_destroy_timer -= delta
	if _dead_lock_timer > 0.0:
		_dead_lock_timer -= delta

	up_direction = Vector3.UP
	current_normal = current_normal.slerp(Vector3.UP, clampf(normal_smoothing * delta, 0.0, 1.0)).normalized()

	velocity.y -= gravity_strength * delta
	var prev_vel := velocity
	move_and_slide()

	if get_slide_collision_count() > 0 and death_fall_bounce > 0.0:
		var bounced := false
		for i in range(get_slide_collision_count()):
			var col := get_slide_collision(i)
			var n := col.get_normal()
			if prev_vel.dot(n) < -0.5:
				var reflected := prev_vel.bounce(n) * death_fall_bounce
				var horiz_slide := n.slide(Vector3.UP)
				if horiz_slide.length_squared() > 0.001:
					reflected += horiz_slide.normalized() * 1.4
				velocity = reflected
				bounced = true
				break
		if bounced:
			_log("[REBOTE CAÍDA] %s rebotó en caída -> vel=%s" % [name, velocity.snapped(Vector3(0.01, 0.01, 0.01))])

	_apply_rotation(delta)

	if _fall_destroy_timer <= 0.0:
		_log("%s: Cayó durante %.1fs -> Borrando enemigo (queue_free)." % [_hit_case_label, fall_death_duration])
		queue_free()


func _recover_to_alive_path() -> void:
	if is_dead_falling or state == EnemyState.DYING_FALL:
		return
	_detect_surfaces()
	if surface_detected:
		current_normal = nearest_surface_normal
		target_normal = nearest_surface_normal

	var player := _find_player()
	if player != null and _can_chase_player(player):
		_set_state(EnemyState.CHASE, "%s: VIVO y persiguiendo" % _hit_case_label)
	else:
		_pick_next_patrol_target()
		_set_state(EnemyState.PATROL, "%s: VIVO y vuelve a su camino" % _hit_case_label)


func _on_top_area_body_entered(body: Node3D) -> void:
	if body == self or is_dead_falling or state == EnemyState.DYING_FALL:
		return
	if body.has_method("modify_health"):
		_log("Jugador tocó parte superior de %s (Modo encaramar / sin daño)." % name)


func _on_top_area_body_exited(body: Node3D) -> void:
	if body == self or is_dead_falling or state == EnemyState.DYING_FALL:
		return
	if body.has_method("modify_health"):
		_log("Jugador salió de parte superior de %s." % name)


# ==========================================
# AGARRE Y LANZAMIENTO
# ==========================================

func can_be_grabbed_by(player: Node3D) -> bool:
	if is_dead_falling or state == EnemyState.HELD or state == EnemyState.THROWN or state == EnemyState.DYING_FALL:
		return false
	if state == EnemyState.STUNNED:
		return true
	if _is_player_on_top(player):
		return true
	return false


func grab_by_player(player: Node3D) -> bool:
	if not can_be_grabbed_by(player):
		_log("No se puede agarrar a %s en estado %s." % [name, _state_name(state)])
		return false

	var caso := "CASO 1 (Estuneado)" if state == EnemyState.STUNNED else "CASO 2 (Encima)"
	_holder_player = player
	_knockback_vel = Vector3.ZERO
	_pending_fall_after_stun = false
	velocity = Vector3.ZERO
	set_collision_mask_value(1, false)
	_set_state(EnemyState.HELD, "Agarrado (%s) -> Mantiene pose bolita (%s)" % [caso, anim_stunned])
	grabbed_by_player.emit(player)
	return true


func _process_held(_delta: float) -> void:
	if not is_instance_valid(_holder_player):
		release_held()
		return
	var anchor: Node3D = _holder_player.get_node_or_null("HoldAnchor")
	if anchor == null:
		anchor = _holder_player.get_node_or_null("HoladAnchor")
	if anchor != null:
		global_position = anchor.global_position
	else:
		var up_vec: Vector3 = _holder_player.get("current_normal") if _holder_player.get("current_normal") != null else Vector3.UP
		global_position = _holder_player.global_position + up_vec * 1.15
	global_basis = _holder_player.global_basis


func release_held() -> void:
	if is_dead_falling or state == EnemyState.DYING_FALL:
		return
	_holder_player = null
	_stun_timer = stun_duration
	set_collision_mask_value(1, true)
	_set_state(EnemyState.STUNNED, "Soltado -> Queda noqueado/bolita %.1fs" % stun_duration)


func launch_enemy(mode: StringName, direction: Vector3, speed: float, upward_boost: float = 0.0) -> void:
	if is_dead_falling or state == EnemyState.DYING_FALL:
		return
	_holder_player = null
	_thrown_timer = max_thrown_time
	set_collision_mask_value(1, true)
	var dir_n := direction.normalized() if direction.length_squared() > 0.001 else Vector3.FORWARD
	if dir_n.length_squared() > 0.0001:
		_move_dir = dir_n
	velocity = dir_n * speed + current_normal * upward_boost
	_set_state(EnemyState.THROWN, "Lanzado | Modo: %s | Vel: %.1f" % [mode, speed])
	launched_by_player.emit(mode, dir_n, speed)


func _process_thrown(delta: float) -> void:
	_thrown_timer -= delta
	_detect_surfaces()
	_update_normal(delta)
	_apply_surface_gravity(delta)
	move_and_slide()
	_apply_rotation(delta)

	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var collider := col.get_collider()
		if collider != self and collider is EnemyBase:
			(collider as EnemyBase).apply_tail_stun(velocity, knockback_force)
			_log("%s impactó a %s durante lanzamiento!" % [name, collider.name])

	if _thrown_timer <= 0.0:
		_detect_surfaces()
		var check_normal := nearest_surface_normal if surface_detected else current_normal
		var up_dot := check_normal.dot(Vector3.UP)
		# Si al terminar la trayectoria está debajo de rama o en pared vertical/tronco -> brinco tangencial y cae 4s hasta morir
		if up_dot < vertical_wall_threshold:
			current_normal = check_normal
			_hit_case_label = "LANZAMIENTO en rama/vertical (up_dot=%.2f)" % up_dot
			_start_dying_fall(true)
		else:
			_recover_to_alive_path()


# ==========================================
# SUPERFICIES DEL ÁRBOL, GRAVEDAD Y ORIENTACIÓN
# ==========================================

func _detect_surfaces() -> void:
	if is_dead_falling or state == EnemyState.DYING_FALL:
		surface_detected = false
		is_grounded = false
		return

	var space := get_world_3d().direct_space_state
	surface_detected = false
	nearest_surface_distance = INF

	var origin := global_position + current_normal * 0.45
	var forward := _move_dir.slide(current_normal).normalized()
	if forward.length_squared() < 0.001:
		forward = Vector3.FORWARD.slide(current_normal).normalized()
	var right := current_normal.cross(forward).normalized()

	var dirs: Array[Vector3] = [
		-current_normal,
		(-current_normal + forward * 0.5).normalized(),
		(-current_normal - forward * 0.5).normalized(),
		(-current_normal + right * 0.5).normalized(),
		(-current_normal - right * 0.5).normalized(),
		forward,
		-forward,
		right,
		-right,
		Vector3.DOWN
	]

	for d in dirs:
		var query := PhysicsRayQueryParameters3D.create(origin, origin + d * probe_distance, tree_collision_mask, [get_rid()])
		query.collide_with_areas = false
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			continue
		if caminable_arbol != null and not _is_child_of(hit["collider"], caminable_arbol):
			continue
		var dist := global_position.distance_to(hit["position"])
		if dist < nearest_surface_distance:
			nearest_surface_distance = dist
			nearest_surface_point = hit["position"]
			nearest_surface_normal = (hit["normal"] as Vector3).normalized()
			surface_detected = true

	if surface_detected:
		if nearest_surface_distance <= attraction_distance:
			target_normal = nearest_surface_normal
		is_grounded = nearest_surface_distance <= ground_distance
	else:
		is_grounded = false


func _update_normal(delta: float) -> void:
	if target_normal.length_squared() < 0.0001:
		target_normal = current_normal if current_normal.length_squared() > 0.0001 else Vector3.UP
	current_normal = current_normal.slerp(target_normal.normalized(), clampf(normal_smoothing * delta, 0.0, 1.0)).normalized()


func _apply_surface_gravity(delta: float) -> void:
	if is_dead_falling or state == EnemyState.DYING_FALL:
		velocity.y -= gravity_strength * delta
		return

	var grav_dir := -current_normal
	if surface_detected:
		var to_surf := nearest_surface_point - global_position
		if to_surf.length_squared() > 0.0001:
			grav_dir = to_surf.normalized()

	if not is_grounded:
		if surface_detected and nearest_surface_distance <= attraction_distance:
			var factor := clampf(1.25 - (nearest_surface_distance / maxf(attraction_distance, 0.1)), 0.35, 1.25)
			velocity += grav_dir * attraction_strength * factor * delta
		velocity += grav_dir * gravity_strength * delta
	else:
		velocity = velocity.slide(current_normal) + grav_dir * 3.0


func _snap_to_surface_if_needed(delta: float) -> void:
	if is_dead_falling or state == EnemyState.DYING_FALL or state == EnemyState.HELD or state == EnemyState.THROWN:
		return
	if surface_detected and nearest_surface_distance > ground_distance and nearest_surface_distance <= (ground_distance * 2.5):
		var to_surf := nearest_surface_point - global_position
		if to_surf.length_squared() > 0.0001:
			var pull_dir := to_surf.normalized()
			var step := minf(nearest_surface_distance - ground_distance, surface_stick_pull_speed * delta)
			global_position += pull_dir * step


func _apply_rotation(delta: float) -> void:
	var up := current_normal.normalized()
	if up.length_squared() < 0.0001:
		up = Vector3.UP

	var forward_dir := _move_dir.slide(up)
	if forward_dir.length_squared() < 0.0001:
		forward_dir = (-global_transform.basis.z).slide(up)
	if forward_dir.length_squared() < 0.0001:
		var ref := Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.90 else Vector3.RIGHT
		forward_dir = up.cross(ref).cross(up)
	forward_dir = forward_dir.normalized()

	var z_axis := forward_dir if invert_forward else -forward_dir
	var x_axis := up.cross(z_axis).normalized()
	z_axis = x_axis.cross(up).normalized()

	var desired_basis := Basis(x_axis, up, z_axis).orthonormalized()
	global_transform.basis = global_transform.basis.orthonormalized().slerp(
		desired_basis,
		clampf(rotation_speed * delta, 0.0, 1.0)
	).orthonormalized()


func _is_child_of(node: Node, ancestor: Node) -> bool:
	var cur: Node = node
	while cur != null:
		if cur == ancestor:
			return true
		cur = cur.get_parent()
	return false


func _process_debug(delta: float) -> void:
	if not OS.is_debug_build() or not debug_console:
		return
	_debug_timer += delta
	if _debug_timer < debug_interval:
		return
	_debug_timer = 0.0
	var timer_txt := "%.1fs" % maxf(0.0, _fall_destroy_timer if state == EnemyState.DYING_FALL else (_thrown_timer if state == EnemyState.THROWN else _stun_timer))
	print("[ENEMIGO:%s] estado=%s | muerto_cayendo=%s | rebote=%.2f | caso=%s | t=%s | up_dot=%.2f" % [
		name,
		_state_name(state),
		is_dead_falling,
		death_fall_bounce,
		_hit_case_label if _hit_case_label != "" else "N/A",
		timer_txt,
		current_normal.dot(Vector3.UP)
	])


func _log(msg: String) -> void:
	if OS.is_debug_build() and debug_console:
		print("[ENEMIGO:%s] %s" % [name, msg])
