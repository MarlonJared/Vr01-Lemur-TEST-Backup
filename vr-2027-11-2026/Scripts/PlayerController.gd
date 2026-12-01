extends CharacterBody3D

signal attack_damage_window_started()
signal attack_damage_window_ended()

@export_category("Configuración del Árbol")
@export var caminable_arbol: Node3D

@export_category("Movimiento y Físicas")
@export var base_speed: float = 6.0
@export var run_speed: float = 9.5
@export var fast_run_speed: float = 12.5
@export var roll_start_speed: float = 8.0
@export var roll_infini_max_speed: float = 14.5
@export var roll_infini_accel: float = 8.0
@export var roll_start_anim_duration: float = 0.22
@export var acceleration: float = 14.0
@export var jump_velocity: float = 13.0
@export var coyote_time_duration: float = 0.18
@export var stand_up_action_name: StringName = &"stand_up"
@export var dash_speed: float = 16.0
@export var air_dash_speed_multiplier: float = 0.85
@export var rotation_speed: float = 14.0

@export_category("Transición Caminar -> Correr -> Fast (Mando vs PC)")
@export var run_analog_threshold: float = 0.65
@export var fast_run_analog_threshold: float = 0.94
@export var pc_walk_to_run_delay: float = 0.30
@export var pc_run_to_fast_delay: float = 0.85

@export_category("Alineación Visual del Pivot")
@export var pivot_node: Node3D
@export var visual_model_node: Node3D
@export var pivot_local_offset: Vector3 = Vector3.ZERO
@export var pivot_surface_offset: float = 0.0
@export var hanging_pivot_offset: Vector3 = Vector3.ZERO
@export var invert_model_forward: bool = false
@export var direct_look_rotation: bool = false

@export_category("Salto Variable (Pulsar vs Mantener)")
@export var variable_jump_hold_time: float = 0.16
@export var variable_jump_hold_boost: float = 14.0
@export var variable_jump_cut_multiplier: float = 0.75
@export var jump_detach_time: float = 0.12

@export_category("Combo Salto + Golpe hacia Abajo")
@export var air_spin_mini_jump_velocity: float = -9.5
@export var air_spin_down_forward_mix: float = 0.0
@export var air_spin_prev_vel_boost: float = 0.20
@export var air_spin_tangential_retention: float = 0.15
@export var air_spin_duration: float = 0.55
@export var air_spin_gravity_scale: float = 1.15

@export_category("Recarga y Ventana de Daño del Ataque")
@export var attack_anim_total_duration: float = 0.9667
@export var attack_windup_duration: float = 0.30
@export var attack_windup_anim_speed: float = 1.40
@export var attack_normal_anim_speed: float = 1.00
@export var attack_blend_out_lead: float = 0.10

@export_category("Agarre y Lanzamiento desde la Cola")
@export var grab_reach_distance: float = 2.4
@export var straight_throw_speed: float = 17.0
@export var parabolic_throw_speed: float = 14.5
@export var parabolic_throw_up_boost: float = 7.5
@export var floor_throw_speed: float = 22.0

@export_category("Gravedad y Seguimiento de Caras en Esquinas")
@export var gravity_strength: float = 26
@export var fall_multiplier: float = 1.05
@export var max_vertical_fall_speed: float = 14.0
@export var attraction_strength: float = 24.0
@export var corner_search_distance: float = 14.0
@export var corner_pull_strength: float = 38.0
@export var max_fall_speed: float = 34.0
@export var air_attack_gravity_scale: float = 0.60

@export_category("Detección de Superficies")
@export var probe_distance: float = 2.5
@export var ground_distance: float = 0.2
@export var attraction_distance: float = 2.5
@export var normal_smoothing: float = 16.0
@export var upside_down_normal_threshold: float = 0.35
@export var upside_down_enter_threshold: float = 0.32
@export var upside_down_exit_threshold: float = 0.40

@export_flags_3d_physics var tree_collision_mask: int = 1

@export_category("Animaciones (StateMachine)")
@export var anim_idle: StringName = &"lemur_idle_normal"
@export var anim_walk: StringName = &"lemur_walk_normal"
@export var anim_run: StringName = &"lemur_run_lemur"
@export var anim_run_fast: StringName = &"lemur_run_lemur_fast"
@export var anim_sneak_idle: StringName = &"lemur_idle_sneaking"
@export var anim_sneak_walk: StringName = &"lemur_walk_sneaking"
@export var anim_jump_1: StringName = &"lemur_jump_normal_part1"
@export var anim_jump_end_correction: StringName = &"lemur_jump_normal_end_correction"
@export var anim_coyote_jump: StringName = &"lemur_tail_jump_double_part2"
@export var anim_fall_1: StringName = &"lemur_jump_normal_part2"
@export var anim_attack: StringName = &"lemur_area_atack_1_attack"
@export var anim_roll_start: StringName = &"lemur_rolling_loop"
@export var anim_roll_infini: StringName = &"lemur_rolling_infini"
@export var anim_dash: StringName = &"lemur_dash_front"
@export var anim_tail_grab_idle: StringName = &"lemur_idle_tail_piching up_loop"
@export var anim_throw_straight: StringName = &"lemur_throw_back"
@export var anim_throw_parabolic: StringName = &"lemur_throw_front"
@export var anim_throw_floor: StringName = &"lemur_jump"
@export var anim_dead: StringName = &"lemur_dead"
@export var anim_fall_dead: StringName = &"lemur_fall_dead"

@export_category("Sincronización Progresiva de Animaciones")
@export var min_walk_anim_speed: float = 0.55
@export var max_walk_anim_speed: float = 1.35
@export var anim_speed_smoothing: float = 10.0
@export var air_anim_delay: float = 0.14
@export var jump_1_min_show_time: float = 0.24
@export var jump_end_correction_window: float = 0.18
@export var jump_grace_time: float = 0.26
@export var jump_momentum_threshold: float = 0.15
@export var min_state_hold_time: float = 0.12
@export var fall_anim_duration: float = 1.35
@export var fall_sync_smoothing: float = 3.5
@export var min_fall_anim_speed: float = 0.35
@export var max_fall_anim_speed: float = 0.70
@export var attack_lock_duration: float = 0.9667
@export var throw_anim_lock_duration: float = 0.32

@export_category("Estadísticas del Jugador")
@export var health: int = 3
@export var max_health: int = 3
@export var saplings: int = 0
@export var max_saplings: int = 1
@export var seeds: int = 0
@export var max_seeds: int = 5
@export var coins: int = 0
@export var fruits: int = 0
@export var max_fruits: int = 1
@export var mushrooms: int = 0
@export var max_mushrooms: int = 1
@export var instruments: int = 0
@export var max_instruments: int = 1
@export var plants: int = 0
@export var max_plants: int = 1

@export_category("Debug y Test de Vida/Muerte")
@export var debug_orientation_logs: bool = true
@export var debug_live_telemetry: bool = true
@export var live_debug_interval: float = 0.25
@export var debug_player_stats: bool = true
@export var stats_print_interval: float = 1.0
@export var enable_test_damage_keys: bool = true

@onready var pivot: Node3D = get_node_or_null("Pivot")
@onready var camera: Camera3D = get_viewport().get_camera_3d()
@onready var anim_tree: AnimationTree = get_node_or_null("AnimationTree")

var anim_playback: AnimationNodeStateMachinePlayback = null
var _state_machine: AnimationNodeStateMachine = null
var _anim_player: AnimationPlayer = null
var _last_anim_state: StringName = &""
var _is_currently_hanging: bool = false
var _action_lock_timer: float = 0.0
var _was_attack_locked: bool = false
var _attack_started_in_air: bool = false
var _attack_just_finished: bool = false
var _state_hold_timer: float = 0.0
var _air_timer: float = 0.0
var _jump_show_timer: float = 0.0
var _just_jumped_grace_timer: float = 0.0
var _jump_detach_timer: float = 0.0
var _coyote_timer: float = 0.0
var _walk_to_run_timer: float = 0.0
var _last_debug_hanging_state: Variant = null
var _live_debug_timer: float = 0.0

var can_deal_attack_damage: bool = false
var _is_attacking: bool = false
var _attack_elapsed: float = 0.0
var _attack_target_duration: float = 0.9667

var _nearby_face_found: bool = false
var _nearby_face_point: Vector3 = Vector3.ZERO
var _nearby_face_normal: Vector3 = Vector3.UP
var _nearby_face_dist: float = INF

var _air_spin_used_this_jump: bool = false
var _is_air_spinning: bool = false
var _air_spin_timer: float = 0.0
var _jump_origin_pos: Vector3 = Vector3.ZERO

var is_dead: bool = false
var _k_key_was_down: bool = false
var _r_key_was_down: bool = false

var _stats_elapsed_time: float = 0.0
var _stats_print_timer: float = 0.0
var _last_stats_signature: String = ""

var _move_input_strength: float = 0.0
var _locomotion_tier: int = 0 # 0 = caminar, 1 = correr intermedio, 2 = fast run
var _is_running_state: bool = false
var _move_anim_speed_scale: float = 1.0
var _jump_hold_timer: float = 0.0
var _jump_button_released_early: bool = false

var _jump_stage: int = 0
var _jump_up_dir: Vector3 = Vector3.UP
var _in_fall_phase: bool = false
var _fall_anim_locked: bool = false
var _landing_distance: float = 6.0
var _landing_point: Vector3 = Vector3.ZERO
var _landing_normal: Vector3 = Vector3.UP
var _fall_anim_progress: float = 0.0
var _fall_anim_speed_scale: float = 0.45

var current_normal: Vector3 = Vector3.UP
var target_normal: Vector3 = Vector3.UP
var last_move_dir: Vector3 = Vector3.FORWARD
var is_grounded: bool = false
var _was_grounded: bool = false

# --- VARIABLES DE ESTADO Y MECÁNICAS ---
var has_item_to_throw: bool = false
var is_holding_enemy: bool = false
var held_enemy: Node = null

var dash_cooldown: float = 0.0
var dash_lock_timer: float = 0.0
const DASH_COOLDOWN_TIME: float = 1.5

var is_rolling: bool = false
var _roll_held_time: float = 0.0
var _roll_boost_speed: float = 0.0

var jump_count: int = 0
const MAX_JUMPS: int = 1

var surface_detected: bool = false
var nearest_surface_point: Vector3 = Vector3.ZERO
var nearest_surface_normal: Vector3 = Vector3.UP
var nearest_surface_distance: float = INF


func _get_active_pivot() -> Node3D:
	if is_instance_valid(pivot_node):
		return pivot_node
	if is_instance_valid(pivot):
		return pivot
	return self


func _get_visual_model() -> Node3D:
	if is_instance_valid(visual_model_node):
		return visual_model_node
	var fallback_model: Node = get_node_or_null("lemur_idle_normal")
	if fallback_model is Node3D:
		return fallback_model as Node3D
	return null


func _ready() -> void:
	add_to_group("player")
	var active_pivot: Node3D = _get_active_pivot()
	if active_pivot != self:
		active_pivot.scale = Vector3.ONE
		active_pivot.position = pivot_local_offset + Vector3(0.0, pivot_surface_offset, 0.0)
	health = clampi(health, 0, max_health)
	saplings = clampi(saplings, 0, max_saplings)
	seeds = clampi(seeds, 0, max_seeds)
	is_dead = health <= 0
	_is_currently_hanging = current_normal.dot(Vector3.UP) <= upside_down_normal_threshold
	if anim_tree:
		anim_tree.active = true
		if anim_tree.has_method("setup_state_machine_from_player"):
			anim_tree.call("setup_state_machine_from_player", false)
		if anim_tree.anim_player != NodePath(""):
			var player_node: Node = anim_tree.get_node_or_null(anim_tree.anim_player)
			if player_node is AnimationPlayer:
				_anim_player = player_node as AnimationPlayer
				_anim_player.speed_scale = 1.0
		if anim_tree.tree_root is AnimationNodeStateMachine:
			_state_machine = anim_tree.tree_root as AnimationNodeStateMachine
		var playback_variant: Variant = anim_tree.get("parameters/playback")
		if playback_variant is AnimationNodeStateMachinePlayback:
			anim_playback = playback_variant
			if is_dead:
				_travel_to(anim_dead, true, true, true)
			else:
				_travel_to(anim_idle, true, true, true)

	_print_player_statistics()


func _physics_process(delta: float) -> void:
	_process_test_damage_inputs()
	_process_player_statistics(delta)

	if is_dead:
		_release_held_enemy_if_any()
		_end_attack_state(false)
		velocity = velocity.slide(current_normal)
		move_and_slide()
		apply_rotation(delta)
		update_animation_state(delta)
		_process_live_debug(delta)
		return

	if dash_cooldown > 0.0:
		dash_cooldown -= delta

	if dash_lock_timer > 0.0:
		dash_lock_timer -= delta

	if _action_lock_timer > 0.0 and not _is_attacking:
		_action_lock_timer -= delta
		_was_attack_locked = true

	if _state_hold_timer > 0.0:
		_state_hold_timer -= delta

	if _jump_show_timer > 0.0:
		_jump_show_timer -= delta

	if _just_jumped_grace_timer > 0.0:
		_just_jumped_grace_timer -= delta

	if _jump_detach_timer > 0.0:
		_jump_detach_timer -= delta

	_update_attack_windup_and_damage(delta)
	_update_air_spin(delta)

	_was_grounded = is_grounded
	detect_surfaces()
	_update_coyote_time(delta)
	update_normal_transition(delta)
	up_direction = current_normal

	handle_gameplay_actions()
	_update_roll_state(delta)
	apply_gravity(delta)
	handle_jump(delta)

	if dash_lock_timer <= 0.0:
		apply_movement(delta)

	_clamp_runaway_velocity()

	move_and_slide()
	apply_rotation(delta)
	_debug_log_orientation()
	update_animation_state(delta)
	_process_live_debug(delta)


func _update_coyote_time(delta: float) -> void:
	if is_grounded:
		_coyote_timer = coyote_time_duration
	else:
		if _was_grounded and _jump_stage == 0 and _jump_detach_timer <= 0.0:
			_coyote_timer = coyote_time_duration
		elif _coyote_timer > 0.0:
			_coyote_timer = maxf(0.0, _coyote_timer - delta)


func _is_stand_up_just_pressed() -> bool:
	if stand_up_action_name != &"" and InputMap.has_action(stand_up_action_name) and Input.is_action_just_pressed(stand_up_action_name):
		return true
	if InputMap.has_action("stand") and Input.is_action_just_pressed("stand"):
		return true
	return Input.is_key_pressed(KEY_C) and _last_anim_state != &"__c_held__"


func _is_extend_tail_held() -> bool:
	return InputMap.has_action("extend_tail") and Input.is_action_pressed("extend_tail")


func _is_roll_held() -> bool:
	return InputMap.has_action("roll") and Input.is_action_pressed("roll")


func _update_roll_state(delta: float) -> void:
	var roll_held := _is_roll_held()
	if is_rolling:
		if roll_held:
			_roll_held_time += delta
			if _roll_held_time >= roll_start_anim_duration:
				_roll_boost_speed = move_toward(_roll_boost_speed, roll_infini_max_speed, roll_infini_accel * delta)
			else:
				_roll_boost_speed = maxf(_roll_boost_speed, roll_start_speed)
		else:
			is_rolling = false
			_roll_held_time = 0.0
			_roll_boost_speed = 0.0
	else:
		_roll_held_time = 0.0
		_roll_boost_speed = 0.0


func _begin_attack_state(total_duration: float, in_air: bool) -> void:
	var was_dealing := can_deal_attack_damage
	_is_attacking = true
	_attack_started_in_air = in_air
	_attack_just_finished = false
	_attack_elapsed = 0.0
	_attack_target_duration = maxf(total_duration, attack_windup_duration + 0.05)
	_was_attack_locked = true
	can_deal_attack_damage = false
	_action_lock_timer = _attack_target_duration
	if in_air:
		_in_fall_phase = true
		_fall_anim_locked = true
		_precalculate_landing_surface()
		_jump_stage = 1
	if was_dealing:
		attack_damage_window_ended.emit()


func _end_attack_state(notify_finished: bool = true) -> void:
	var was_attacking := _is_attacking
	var was_dealing := can_deal_attack_damage
	_is_attacking = false
	_attack_elapsed = 0.0
	_action_lock_timer = 0.0
	can_deal_attack_damage = false
	if was_attacking and notify_finished:
		_attack_just_finished = true
	if was_dealing:
		attack_damage_window_ended.emit()


func _update_attack_windup_and_damage(delta: float) -> void:
	if not _is_attacking:
		if can_deal_attack_damage:
			can_deal_attack_damage = false
			attack_damage_window_ended.emit()
		return

	var anim_spd := _get_current_attack_anim_speed()
	_attack_elapsed += delta * anim_spd
	_action_lock_timer = maxf(0.0, _attack_target_duration - _attack_elapsed)

	var windup_target := maxf(0.0, attack_windup_duration)

	if not can_deal_attack_damage and _attack_elapsed >= windup_target:
		can_deal_attack_damage = true
		attack_damage_window_started.emit()
		if OS.is_debug_build() and debug_orientation_logs:
			print("[DEBUG ATAQUE] Recarga completada (", snappedf(_attack_elapsed, 0.01), "s) -> ¡PUEDE HACER DAÑO!")

	var blend_lead := clampf(attack_blend_out_lead, 0.0, 0.12)
	var finish_point := maxf(windup_target + 0.05, _attack_target_duration - blend_lead)

	if _attack_elapsed >= finish_point and not _is_air_spinning:
		_end_attack_state(true)


func _get_current_attack_anim_speed() -> float:
	if not _is_attacking:
		return 1.0
	if _attack_elapsed < maxf(0.0, attack_windup_duration):
		return maxf(0.1, attack_windup_anim_speed)
	return maxf(0.1, attack_normal_anim_speed)


func _clamp_runaway_velocity() -> void:
	if velocity.length() > max_fall_speed:
		velocity = velocity.normalized() * max_fall_speed


func _update_air_spin(delta: float) -> void:
	if is_grounded and _jump_detach_timer <= 0.0:
		_stop_air_spin(true)
		return

	if _is_air_spinning:
		_air_spin_timer -= delta
		if _air_spin_timer <= 0.0:
			_stop_air_spin(false)
			_end_attack_state(true)
			_in_fall_phase = true
			_fall_anim_locked = true
			_precalculate_landing_surface()


func _stop_air_spin(reset_combo_availability: bool) -> void:
	_is_air_spinning = false
	_air_spin_timer = 0.0
	if reset_combo_availability:
		_air_spin_used_this_jump = false


# ==========================================
# AGARRE Y LANZAMIENTO DESDE LA COLA (INPUTMAP)
# ==========================================

func _release_held_enemy_if_any() -> void:
	if is_instance_valid(held_enemy) and held_enemy.has_method("release_held"):
		held_enemy.call("release_held")
	held_enemy = null
	is_holding_enemy = false
	has_item_to_throw = false


func _handle_tail_grab_and_throw() -> void:
	if is_holding_enemy and not is_instance_valid(held_enemy):
		held_enemy = null
		is_holding_enemy = false
		has_item_to_throw = false

	var lb_held := _is_extend_tail_held()
	var a_held := _is_jump_pressed()

	var fire_pressed := false
	if InputMap.has_action("throw") and Input.is_action_just_pressed("throw"):
		fire_pressed = true
	elif is_holding_enemy and InputMap.has_action("attack_tail") and Input.is_action_just_pressed("attack_tail"):
		fire_pressed = true

	if is_holding_enemy and is_instance_valid(held_enemy):
		if fire_pressed:
			_throw_held_enemy(lb_held, a_held)
		return

	if InputMap.has_action("grab") and Input.is_action_just_pressed("grab"):
		_try_grab_nearby_enemy()


func _try_grab_nearby_enemy() -> void:
	if is_holding_enemy:
		print("[COLA] Solo puedes cargar 1 enemigo a la vez.")
		return

	var best_enemy: Node = null
	var best_dist: float = grab_reach_distance

	for node in get_tree().get_nodes_in_group("enemies"):
		if not (node is Node3D):
			continue
		var dist := global_position.distance_to((node as Node3D).global_position)
		if dist <= best_dist and node.has_method("can_be_grabbed_by") and bool(node.call("can_be_grabbed_by", self)):
			best_dist = dist
			best_enemy = node

	if best_enemy != null and bool(best_enemy.call("grab_by_player", self)):
		held_enemy = best_enemy
		is_holding_enemy = true
		has_item_to_throw = true
		print("[COLA] Enemigo agarrado (1/1): %s" % best_enemy.name)
	else:
		print("[COLA] No hay enemigo agarrable cerca (debe estar STUNEADO o con el jugador ENCIMA).")


func _throw_held_enemy(lb_held: bool, a_held: bool) -> void:
	if not is_instance_valid(held_enemy):
		return

	var down_dir := -current_normal.normalized()
	var forward_dir := last_move_dir.slide(current_normal).normalized()
	if forward_dir.length_squared() < 0.001:
		forward_dir = (-global_transform.basis.z).slide(current_normal).normalized()

	var mode: StringName = &""
	var throw_dir: Vector3 = forward_dir
	var spd: float = straight_throw_speed
	var up_boost: float = 0.0
	var throw_anim_name: StringName = anim_throw_straight

	if lb_held:
		mode = &"DISPARO_PARABOLICO (LB/E + X)"
		throw_dir = (forward_dir * 0.80 + current_normal * 0.60).normalized()
		spd = parabolic_throw_speed
		up_boost = parabolic_throw_up_boost
		throw_anim_name = anim_throw_parabolic
	elif a_held:
		mode = &"DISPARO_AL_PISO (A + X)"
		throw_dir = down_dir
		spd = floor_throw_speed
		up_boost = 0.0
		throw_anim_name = anim_throw_floor
	else:
		mode = &"DISPARO_RECTO (X)"
		throw_dir = forward_dir
		spd = straight_throw_speed
		up_boost = 0.0
		throw_anim_name = anim_throw_straight

	var enemy_to_launch := held_enemy
	held_enemy = null
	is_holding_enemy = false
	has_item_to_throw = false

	if enemy_to_launch.has_method("launch_enemy"):
		enemy_to_launch.call("launch_enemy", mode, throw_dir, spd, up_boost)

	if _has_state(throw_anim_name):
		_action_lock_timer = maxf(_action_lock_timer, throw_anim_lock_duration)
		_travel_to(throw_anim_name, true, false, false)

	print("[COLA] Lanzado -> %s | dir=%s | vel=%.1f" % [mode, throw_dir.snapped(Vector3(0.01, 0.01, 0.01)), spd])


# ==========================================
# TEST DE DAÑO, MUERTE Y RESPAWN
# ==========================================

func _process_test_damage_inputs() -> void:
	if not OS.is_debug_build() or not enable_test_damage_keys:
		return

	if Input.is_key_pressed(KEY_K):
		if not _k_key_was_down:
			_k_key_was_down = true
			modify_health(-1)
	else:
		_k_key_was_down = false

	if Input.is_key_pressed(KEY_R):
		if not _r_key_was_down:
			_r_key_was_down = true
			reset_health_test()
	else:
		_r_key_was_down = false


func modify_health(delta_hp: int) -> void:
	var prev_hp := health
	health = clampi(health + delta_hp, 0, max_health)

	if OS.is_debug_build():
		print("[DEBUG VIDA] Cambio: ", delta_hp, " | Vida: ", prev_hp, " -> ", health, "/", max_health)

	if health <= 0 and not is_dead:
		_trigger_death()
	elif health > 0 and is_dead:
		is_dead = false
		_last_anim_state = &""
		_travel_to(anim_idle, true, true)

	_print_player_statistics()


func _trigger_death() -> void:
	is_dead = true
	var was_airborne := not is_grounded
	velocity = Vector3.ZERO
	_action_lock_timer = 0.0
	dash_lock_timer = 0.0
	is_rolling = false
	_roll_held_time = 0.0
	_roll_boost_speed = 0.0
	_release_held_enemy_if_any()
	_end_attack_state(false)
	_stop_air_spin(true)
	_reset_jump_flow()
	var target_death_anim := anim_fall_dead if (was_airborne and _has_state(anim_fall_dead)) else anim_dead
	_travel_to(target_death_anim, true, true, true)


func reset_health_test() -> void:
	is_dead = false
	health = max_health
	velocity = Vector3.ZERO
	_action_lock_timer = 0.0
	dash_lock_timer = 0.0
	jump_count = 0
	is_rolling = false
	_roll_held_time = 0.0
	_roll_boost_speed = 0.0
	_release_held_enemy_if_any()
	_end_attack_state(false)
	_stop_air_spin(true)
	_reset_jump_flow()
	_last_anim_state = &""
	_travel_to(anim_idle, true, true, true)
	_print_player_statistics()


# ==========================================
# ESTADÍSTICAS EN TIEMPO REAL
# ==========================================

func _format_time_mm_ss(seconds_total: float) -> String:
	var total_sec := maxi(0, int(floor(seconds_total)))
	var mins := int(total_sec / 60.0)
	var secs := total_sec % 60
	return "%02d:%02d" % [mins, secs]


func _build_stats_signature() -> String:
	return "%d/%d|%d/%d|%d/%d|%d|%d/%d|%d/%d|%d/%d|%d/%d|%s" % [
		health, max_health,
		saplings, max_saplings,
		seeds, max_seeds,
		coins,
		fruits, max_fruits,
		mushrooms, max_mushrooms,
		instruments, max_instruments,
		plants, max_plants,
		"DEAD" if is_dead else "ALIVE"
	]


func _print_player_statistics() -> void:
	var time_str := _format_time_mm_ss(_stats_elapsed_time)
	_last_stats_signature = _build_stats_signature()
	print("========== PLAYER STATISTICS ==========")
	print("HEALTH: %d/%d" % [health, max_health])
	print("SAPLING: %d/%d" % [saplings, max_saplings])
	print("SEEDS: %d/%d" % [seeds, max_seeds])
	print("COINS: %d" % [coins])
	print("FRUITS: %d/%d" % [fruits, max_fruits])
	print("MUSHROOMS: %d/%d" % [mushrooms, max_mushrooms])
	print("INSTRUMENTS: %d/%d" % [instruments, max_instruments])
	print("PLANTS: %d/%d" % [plants, max_plants])
	print("TIME: %s" % [time_str])


func _process_player_statistics(delta: float) -> void:
	if not OS.is_debug_build() or not debug_player_stats:
		return

	_stats_elapsed_time += delta
	_stats_print_timer += delta

	var current_sig := _build_stats_signature()
	var value_changed := current_sig != _last_stats_signature
	var interval_reached := _stats_print_timer >= maxf(0.1, stats_print_interval)

	if value_changed or interval_reached:
		_stats_print_timer = 0.0
		_print_player_statistics()


func collect_sapling(amount: int = 1) -> void:
	saplings = mini(saplings + amount, max_saplings)
	var stat_mgr: Node = get_node_or_null("/root/StatisticsManager")
	if stat_mgr and stat_mgr.has_method("collect_sapling"):
		stat_mgr.call("collect_sapling", amount)
	_print_player_statistics()


func collect_seed(amount: int = 1) -> void:
	seeds = mini(seeds + amount, max_seeds)
	var stat_mgr: Node = get_node_or_null("/root/StatisticsManager")
	if stat_mgr and stat_mgr.has_method("collect_seed"):
		stat_mgr.call("collect_seed", amount)
	_print_player_statistics()


func collect_coin(amount: int = 1) -> void:
	coins += amount
	_print_player_statistics()


func collect_fruit(amount: int = 1) -> void:
	fruits += amount
	_print_player_statistics()


func collect_mushroom(amount: int = 1) -> void:
	mushrooms += amount
	_print_player_statistics()


func collect_instrument(amount: int = 1) -> void:
	instruments += amount
	_print_player_statistics()


func collect_plant(amount: int = 1) -> void:
	plants += amount
	_print_player_statistics()


# ==========================================
# DEBUG EN VIVO Y ORIENTACIÓN (SOLO EN BUILD DEBUG)
# ==========================================

func _process_live_debug(delta: float) -> void:
	if not OS.is_debug_build() or not debug_live_telemetry:
		return

	_live_debug_timer += delta
	if _live_debug_timer < live_debug_interval:
		return
	_live_debug_timer = 0.0

	var current_anim_node: StringName = &""
	if anim_playback != null:
		current_anim_node = anim_playback.get_current_node()

	var horiz_spd := velocity.slide(current_normal).length()
	var vert_spd := velocity.dot(current_normal)
	var dist_txt := "INF" if nearest_surface_distance == INF else str(snappedf(nearest_surface_distance, 0.01))

	print(
		"[LIVE] pos=", global_position.snapped(Vector3(0.01, 0.01, 0.01)),
		" | hp=", health, "/", max_health,
		" | dead=", is_dead,
		" | hang=", is_hanging_upside_down(),
		" | gnd=", is_grounded,
		" | coy=", snappedf(_coyote_timer, 0.01),
		" | dist=", dist_txt,
		" | vel(h/v)=", snappedf(horiz_spd, 0.01), "/", snappedf(vert_spd, 0.01),
		" | tier=", _locomotion_tier,
		" | roll=", is_rolling,
		" | hold=", is_holding_enemy,
		" | anim=", current_anim_node
	)


func is_hanging_upside_down() -> bool:
	var dot_up: float = current_normal.dot(Vector3.UP)
	var enter_thresh: float = minf(upside_down_enter_threshold, upside_down_normal_threshold)
	var exit_thresh: float = maxf(upside_down_exit_threshold, enter_thresh + 0.06)
	if _is_currently_hanging:
		if dot_up >= exit_thresh:
			_is_currently_hanging = false
	else:
		if dot_up <= enter_thresh:
			_is_currently_hanging = true
	return _is_currently_hanging


func _debug_log_orientation() -> void:
	if not OS.is_debug_build() or not debug_orientation_logs:
		return
	var hanging := is_hanging_upside_down()
	if _last_debug_hanging_state != hanging:
		_last_debug_hanging_state = hanging
		var orient_label := "COLGADO / ABAJO AGARRADO (SNEAK)" if hanging else "DE PIE / NORMAL (WALK/IDLE)"
		print("[DEBUG ORIENTACIÓN] ", orient_label, " | dot(UP): ", snappedf(current_normal.dot(Vector3.UP), 0.01))


# ==========================================
# ANIMACIONES (LLAMADOS DESDE EL PLAYER)
# ==========================================

func _has_state(state_name: StringName) -> bool:
	if state_name == &"":
		return false
	if _state_machine == null:
		return true
	return _state_machine.has_node(state_name)


func _resolve_valid_state(state_name: StringName) -> StringName:
	if _has_state(state_name):
		return state_name
	if state_name == anim_run_fast and _has_state(anim_run):
		return anim_run
	if state_name == anim_run and _has_state(anim_walk):
		return anim_walk
	if state_name == anim_roll_infini and _has_state(anim_roll_start):
		return anim_roll_start
	if state_name == anim_roll_start and _has_state(anim_sneak_walk):
		return anim_sneak_walk
	if state_name == anim_coyote_jump and _has_state(anim_jump_1):
		return anim_jump_1
	if state_name == anim_jump_end_correction and _has_state(anim_fall_1):
		return anim_fall_1
	if state_name == anim_tail_grab_idle and _has_state(anim_idle):
		return anim_idle
	if state_name == anim_throw_floor and _has_state(anim_throw_straight):
		return anim_throw_straight
	if state_name == anim_throw_parabolic and _has_state(anim_throw_straight):
		return anim_throw_straight
	if state_name == anim_fall_dead and _has_state(anim_dead):
		return anim_dead
	if _has_state(anim_idle):
		return anim_idle
	return &""


func _apply_anim_speed_scale(target_scale: float, delta: float, instant: bool = false) -> void:
	var clamped_target := clampf(target_scale, 0.25, 2.2)
	var blend := 1.0 if instant else clampf(anim_speed_smoothing * delta, 0.0, 1.0)

	if anim_tree and anim_tree.get("parameters/TimeScale/scale") != null:
		var current_ts: float = float(anim_tree.get("parameters/TimeScale/scale"))
		anim_tree.set("parameters/TimeScale/scale", lerpf(current_ts, clamped_target, blend))

	if is_instance_valid(_anim_player):
		_anim_player.speed_scale = lerpf(_anim_player.speed_scale, clamped_target, blend)


func _travel_to(state_name: StringName, force: bool = false, bypass_hold: bool = false, direct_start: bool = false) -> void:
	if anim_playback == null:
		return
	var target_state := _resolve_valid_state(state_name)
	if target_state == &"":
		return
	if _last_anim_state == target_state and not direct_start:
		return
	if not bypass_hold and _state_hold_timer > 0.0 and not force:
		return
	_last_anim_state = target_state
	_state_hold_timer = min_state_hold_time
	if direct_start:
		anim_playback.start(target_state, true)
	else:
		anim_playback.travel(target_state)


func _start_jump_flow(jump_dir: Vector3) -> void:
	_jump_origin_pos = global_position
	_jump_stage = 1
	_jump_up_dir = jump_dir.normalized() if jump_dir.length_squared() > 0.001 else current_normal.normalized()
	_in_fall_phase = false
	_fall_anim_locked = false
	_landing_distance = 6.0
	_fall_anim_progress = 0.0
	_fall_anim_speed_scale = maxf(min_fall_anim_speed, 0.45)
	_jump_hold_timer = variable_jump_hold_time
	_jump_button_released_early = false
	_jump_show_timer = jump_1_min_show_time
	_just_jumped_grace_timer = jump_grace_time
	_jump_detach_timer = maxf(_jump_detach_timer, jump_detach_time)
	_coyote_timer = 0.0
	_air_timer = 0.0
	_walk_to_run_timer = 0.0
	_locomotion_tier = 0
	_is_running_state = false
	_stop_air_spin(true)

	_travel_to(anim_jump_1, true, true, false)


func _reset_jump_flow() -> void:
	var was_falling := _in_fall_phase or _jump_stage > 0 or _fall_anim_locked
	_jump_stage = 0
	_in_fall_phase = false
	_fall_anim_locked = false
	_landing_distance = 6.0
	_fall_anim_progress = 0.0
	_fall_anim_speed_scale = 1.0
	_jump_hold_timer = 0.0
	_jump_button_released_early = false
	_jump_show_timer = 0.0
	_just_jumped_grace_timer = 0.0
	_jump_detach_timer = 0.0
	if was_falling:
		_state_hold_timer = 0.0


func _precalculate_landing_surface() -> float:
	var fall_dir: Vector3 = -current_normal
	if surface_detected and nearest_surface_distance < INF:
		var to_surf: Vector3 = nearest_surface_point - global_position
		if to_surf.length_squared() > 0.001:
			fall_dir = to_surf.normalized()
	elif _nearby_face_found and _nearby_face_dist < INF:
		var to_near: Vector3 = _nearby_face_point - global_position
		if to_near.length_squared() > 0.001:
			fall_dir = to_near.normalized()
	elif _jump_up_dir.length_squared() > 0.001:
		fall_dir = -_jump_up_dir.normalized()

	fall_dir = fall_dir.normalized()

	var space := get_world_3d().direct_space_state
	var origin: Vector3 = global_position
	var to: Vector3 = origin + fall_dir * 40.0
	var query := PhysicsRayQueryParameters3D.create(origin, to, tree_collision_mask, [get_rid()])
	query.collide_with_areas = false
	var hit := space.intersect_ray(query)

	if not hit.is_empty():
		var collider: Variant = hit["collider"]
		if is_node_child_of(collider, caminable_arbol):
			_landing_point = hit["position"]
			_landing_normal = (hit["normal"] as Vector3).normalized()
			_landing_distance = maxf(0.0, origin.distance_to(_landing_point) - ground_distance)
			return _landing_distance

	if surface_detected and nearest_surface_distance < INF:
		_landing_point = nearest_surface_point
		_landing_normal = nearest_surface_normal
		_landing_distance = maxf(0.0, nearest_surface_distance - ground_distance)
		return _landing_distance

	_landing_distance = 6.0
	return _landing_distance


func _update_fall_sync(delta: float, vel_along_up: float) -> void:
	var dist_to_floor := _precalculate_landing_surface()
	var fall_speed := maxf(1.5, -vel_along_up)
	var est_time_to_land := dist_to_floor / fall_speed

	var min_s := clampf(min_fall_anim_speed, 0.15, 0.80)
	var max_s := clampf(max_fall_anim_speed, min_s, 1.0)
	var slow_factor := clampf(est_time_to_land / maxf(fall_anim_duration, 0.2), min_s, max_s)
	_fall_anim_speed_scale = lerpf(_fall_anim_speed_scale, slow_factor, clampf(fall_sync_smoothing * delta, 0.0, 1.0))
	_fall_anim_progress += delta * _fall_anim_speed_scale


func _enter_fall_animation(delta: float, vel_along_up: float) -> void:
	var first_time := not _fall_anim_locked
	_in_fall_phase = true
	_fall_anim_locked = true
	if first_time:
		_precalculate_landing_surface()
	_update_fall_sync(delta, vel_along_up)

	var fall_target := anim_fall_1
	if _landing_distance <= (ground_distance + 1.1) and _has_state(anim_jump_end_correction):
		fall_target = anim_jump_end_correction

	_travel_to(fall_target, first_time, false, false)
	_apply_anim_speed_scale(_fall_anim_speed_scale, delta, false)


func _is_truly_airborne(vel_along_up: float) -> bool:
	if _fall_anim_locked and not is_grounded:
		return true
	if _is_air_spinning:
		return true
	if _just_jumped_grace_timer > 0.0 and _jump_stage > 0:
		return true
	if is_grounded:
		return false
	if surface_detected:
		var hang_grip_dist := maxf(attraction_distance * 0.75, ground_distance * 5.0)
		if is_hanging_upside_down() and nearest_surface_distance <= hang_grip_dist:
			return false
		var curve_safe_dist := maxf(attraction_distance * 0.75, ground_distance * 5.5)
		if _jump_stage == 0 and nearest_surface_distance <= curve_safe_dist:
			return false
		var reattach_dist := maxf(ground_distance * 5.0, 1.0)
		if nearest_surface_distance <= reattach_dist and vel_along_up <= 0.5 and _jump_show_timer <= 0.0 and not _in_fall_phase:
			return false
		if nearest_surface_distance <= maxf(ground_distance * 3.0, 0.65) and vel_along_up > -3.0 and not _in_fall_phase:
			return false
	return true


func _resolve_ground_move_anim() -> StringName:
	match _locomotion_tier:
		2:
			return _resolve_valid_state(anim_run_fast)
		1:
			return _resolve_valid_state(anim_run)
		_:
			return _resolve_valid_state(anim_walk)


func update_animation_state(delta: float) -> void:
	if anim_playback == null:
		return

	if is_dead:
		var death_node := anim_fall_dead if (_last_anim_state == anim_fall_dead and _has_state(anim_fall_dead)) else anim_dead
		_travel_to(death_node, true, true, false)
		_apply_anim_speed_scale(1.0, delta, false)
		return

	var horiz_speed := velocity.slide(current_normal).length()
	var active_max_speed := maxf(roll_infini_max_speed if is_rolling else fast_run_speed, 0.1)
	var analog_ratio := clampf(_move_input_strength, 0.0, 1.0)
	var vel_ratio := clampf(horiz_speed / active_max_speed, 0.0, 1.0)
	var movement_ratio := clampf(analog_ratio * 0.40 + vel_ratio * 0.60, 0.0, 1.0)
	var target_move_speed := lerpf(min_walk_anim_speed, max_walk_anim_speed, movement_ratio)
	_move_anim_speed_scale = lerpf(_move_anim_speed_scale, target_move_speed, clampf(anim_speed_smoothing * delta, 0.0, 1.0))

	var up_ref := _jump_up_dir if _jump_stage > 0 else current_normal
	var vel_along_up := velocity.dot(up_ref)
	var truly_airborne := _is_truly_airborne(vel_along_up) or (not is_grounded and _attack_started_in_air)

	if is_grounded and _just_jumped_grace_timer <= 0.0 and not _is_attacking:
		_stop_air_spin(true)
		_air_timer = 0.0
		if _jump_stage > 0 or _fall_anim_locked:
			_reset_jump_flow()
			jump_count = 0
	elif not truly_airborne and not _fall_anim_locked:
		_air_timer = 0.0
	else:
		_air_timer += delta

	if _is_attacking:
		_travel_to(anim_attack, true, true, false)
		_apply_anim_speed_scale(_get_current_attack_anim_speed(), delta, false)
		return

	if dash_lock_timer > 0.0 and _has_state(anim_dash):
		_travel_to(anim_dash, true, true, false)
		_apply_anim_speed_scale(1.0, delta, false)
		return

	if _attack_just_finished or (_was_attack_locked and _action_lock_timer <= 0.0):
		var finished_in_air := _attack_started_in_air or truly_airborne or (not is_grounded and nearest_surface_distance > ground_distance * 1.5)
		_attack_just_finished = false
		_was_attack_locked = false
		_attack_started_in_air = false
		_state_hold_timer = 0.0

		if finished_in_air:
			if _jump_stage == 0:
				_jump_stage = 1
				_jump_up_dir = current_normal.normalized()
			_enter_fall_animation(delta, vel_along_up)
			return
		else:
			var is_hanging_after_atk := is_hanging_upside_down()
			var moving_after_atk := horiz_speed > 0.35 or _move_input_strength > 0.20
			var ground_target: StringName = anim_idle
			if is_holding_enemy:
				ground_target = _resolve_ground_move_anim() if moving_after_atk else anim_tail_grab_idle
			elif is_rolling:
				ground_target = anim_roll_infini if _roll_held_time >= roll_start_anim_duration else anim_roll_start
			elif is_hanging_after_atk:
				ground_target = anim_sneak_walk if moving_after_atk else anim_sneak_idle
			else:
				ground_target = _resolve_ground_move_anim() if moving_after_atk else anim_idle
			_travel_to(ground_target, false, true, false)
			_apply_anim_speed_scale(1.0, delta, false)
			return

	if _action_lock_timer > 0.0:
		_apply_anim_speed_scale(1.0, delta, false)
		return

	# Ventana de Coyote Time al caer de un borde sin haber saltado aún
	if not is_grounded and _jump_stage == 0 and _coyote_timer > 0.0 and _has_state(anim_coyote_jump):
		_travel_to(anim_coyote_jump, false, false, false)
		_apply_anim_speed_scale(1.0, delta, false)
		return

	if _fall_anim_locked and not is_grounded:
		if _jump_stage == 0:
			_jump_stage = 1
			_jump_up_dir = current_normal.normalized()
		_enter_fall_animation(delta, vel_along_up)
		return

	var effective_air_delay := maxf(air_anim_delay, 0.12)

	if truly_airborne and _jump_stage == 1:
		if _jump_show_timer > 0.0 and not _in_fall_phase:
			if _last_anim_state != anim_jump_1:
				_travel_to(anim_jump_1, false, false, false)
			_apply_anim_speed_scale(1.0, delta, false)
			return

		if vel_along_up > jump_momentum_threshold and not _in_fall_phase:
			_apply_anim_speed_scale(1.0, delta, false)
			return

		_enter_fall_animation(delta, vel_along_up)
		return

	if truly_airborne and _air_timer >= effective_air_delay:
		if _jump_stage == 0:
			_jump_stage = 1
			_jump_up_dir = current_normal.normalized()
		if vel_along_up < -jump_momentum_threshold:
			_enter_fall_animation(delta, vel_along_up)
			return

	var currently_moving_anim: bool = (
		_last_anim_state == anim_walk
		or _last_anim_state == anim_run
		or _last_anim_state == anim_run_fast
		or _last_anim_state == anim_sneak_walk
		or _last_anim_state == anim_roll_start
		or _last_anim_state == anim_roll_infini
	)
	var is_moving: bool = (horiz_speed > 0.25 or _move_input_strength > 0.15) if currently_moving_anim else (horiz_speed > 0.52 or _move_input_strength > 0.28)

	var is_hanging_now := is_hanging_upside_down()
	var can_run_now := is_moving and not is_rolling and not is_hanging_now
	if can_run_now:
		_walk_to_run_timer += delta
		var is_analog_stick := _move_input_strength > 0.02 and _move_input_strength < 0.98
		if is_analog_stick:
			if _move_input_strength >= fast_run_analog_threshold:
				_locomotion_tier = 2
			elif _move_input_strength >= run_analog_threshold:
				_locomotion_tier = 1
			else:
				_locomotion_tier = 0
		else:
			if _walk_to_run_timer >= pc_run_to_fast_delay:
				_locomotion_tier = 2
			elif _walk_to_run_timer >= pc_walk_to_run_delay:
				_locomotion_tier = 1
			else:
				_locomotion_tier = 0
		_is_running_state = _locomotion_tier >= 1
	else:
		_walk_to_run_timer = 0.0
		_locomotion_tier = 0
		_is_running_state = false

	var target_surface_anim: StringName = anim_idle

	if is_holding_enemy:
		if is_moving:
			target_surface_anim = anim_sneak_walk if is_hanging_now else _resolve_ground_move_anim()
		else:
			target_surface_anim = anim_tail_grab_idle
	elif is_rolling:
		if _roll_held_time >= roll_start_anim_duration:
			target_surface_anim = anim_roll_infini
		else:
			target_surface_anim = anim_roll_start
	elif is_hanging_now:
		target_surface_anim = anim_sneak_walk if is_moving else anim_sneak_idle
	else:
		target_surface_anim = _resolve_ground_move_anim() if is_moving else anim_idle

	_travel_to(target_surface_anim, false, false, false)

	var anim_speed_target := _move_anim_speed_scale if is_moving else (0.5 if is_rolling else 1.0)
	_apply_anim_speed_scale(anim_speed_target, delta, false)


# ==========================================
# TRANSICIÓN DE NORMALES
# ==========================================

func update_normal_transition(delta: float) -> void:
	if target_normal.length_squared() > 0.0001:
		target_normal = target_normal.normalized()
	else:
		target_normal = Vector3.UP
	current_normal = current_normal.slerp(target_normal, clampf(normal_smoothing * delta, 0.0, 1.0)).normalized()


# ==========================================
# GRAVEDAD, ATRACCIÓN Y GUÍA HACIA CARAS DEL ÁRBOL
# ==========================================

func apply_gravity(delta: float) -> void:
	if _jump_detach_timer > 0.0 and not is_grounded and not _is_air_spinning:
		return

	var gravity_dir: Vector3 = -current_normal

	if not is_grounded:
		var air_factor := 1.0
		if _is_air_spinning:
			air_factor = air_spin_gravity_scale
		elif _action_lock_timer > 0.0:
			air_factor = air_attack_gravity_scale

		if surface_detected and nearest_surface_distance <= attraction_distance and nearest_surface_distance > 0.55 and not _is_air_spinning:
			var to_surface: Vector3 = nearest_surface_point - global_position
			if to_surface.length_squared() > 0.001:
				gravity_dir = to_surface.normalized()
				var distance_factor: float = clampf(1.0 - nearest_surface_distance / attraction_distance, 0.0, 1.0)
				var attraction: float = attraction_strength * distance_factor * air_factor
				velocity += gravity_dir * attraction * delta
		elif _nearby_face_found and not _is_air_spinning:
			var to_nearby: Vector3 = _nearby_face_point - global_position
			if to_nearby.length_squared() > 0.001:
				var guide_dir: Vector3 = to_nearby.normalized()
				var prox_factor: float = clampf(1.0 - (_nearby_face_dist / maxf(corner_search_distance, 0.1)), 0.2, 1.0)
				velocity += guide_dir * corner_pull_strength * prox_factor * delta
				var away_speed: float = maxf(0.0, -velocity.dot(guide_dir))
				velocity += guide_dir * away_speed * clampf(10.0 * delta, 0.0, 1.0)
				gravity_dir = guide_dir

		var active_gravity: float = gravity_strength * air_factor
		if velocity.dot(gravity_dir) > 0.0 and not _is_air_spinning:
			active_gravity *= fall_multiplier

		velocity += gravity_dir * active_gravity * delta

		var speed_into_gravity := velocity.dot(gravity_dir)
		if speed_into_gravity > max_vertical_fall_speed:
			velocity -= gravity_dir * (speed_into_gravity - max_vertical_fall_speed)
	else:
		velocity = velocity.slide(current_normal) - current_normal * 4.0


# ==========================================
# DETECCIÓN Y PRE-CÁLCULO DE CARAS CERCANAS
# ==========================================

func _precalculate_nearby_tree_face(space: PhysicsDirectSpaceState3D, forward: Vector3, right: Vector3) -> void:
	_nearby_face_found = false
	_nearby_face_dist = INF

	var vel_dir: Vector3 = forward
	if velocity.length_squared() > 0.25:
		vel_dir = velocity.normalized()

	var search_dirs: Array[Vector3] = [
		-current_normal,
		current_normal,
		vel_dir,
		(vel_dir - current_normal * 0.5).normalized(),
		(vel_dir + current_normal * 0.5).normalized(),
		(forward - current_normal * 0.6).normalized(),
		(-forward - current_normal * 0.6).normalized(),
		(right - current_normal * 0.6).normalized(),
		(-right - current_normal * 0.6).normalized(),
		(forward + current_normal * 0.6).normalized(),
		(-forward + current_normal * 0.6).normalized(),
		(right + current_normal * 0.6).normalized(),
		(-right + current_normal * 0.6).normalized(),
		forward,
		-forward,
		right,
		-right,
		Vector3.DOWN,
		Vector3.UP
	]

	for dir in search_dirs:
		if dir.length_squared() < 0.0001:
			continue
		var dir_n: Vector3 = dir.normalized()
		var to: Vector3 = global_position + dir_n * corner_search_distance
		var query := PhysicsRayQueryParameters3D.create(global_position, to, tree_collision_mask, [get_rid()])
		query.collide_with_areas = false

		var hit := space.intersect_ray(query)
		if hit.is_empty():
			continue

		var collider: Variant = hit["collider"]
		if not is_node_child_of(collider, caminable_arbol):
			continue

		var hit_pt: Vector3 = hit["position"]
		var hit_norm: Vector3 = hit["normal"].normalized()
		var dist: float = global_position.distance_to(hit_pt)

		if dist < _nearby_face_dist:
			_nearby_face_dist = dist
			_nearby_face_point = hit_pt
			_nearby_face_normal = hit_norm
			_nearby_face_found = true


func detect_surfaces() -> void:
	var space := get_world_3d().direct_space_state
	surface_detected = false
	nearest_surface_distance = INF
	var best_normal: Vector3 = current_normal
	var best_point: Vector3 = Vector3.ZERO

	var ray_origin: Vector3 = global_position + current_normal * 0.4

	var forward: Vector3 = last_move_dir.slide(current_normal).normalized()
	if forward.length_squared() < 0.001:
		forward = Vector3.FORWARD.slide(current_normal).normalized()

	var right: Vector3 = current_normal.cross(forward).normalized()

	var directions: Array[Vector3] = [
		-current_normal,
		(-current_normal + forward * 0.5).normalized(),
		(-current_normal - forward * 0.5).normalized(),
		(-current_normal + right * 0.5).normalized(),
		(-current_normal - right * 0.5).normalized(),
		(-current_normal + forward).normalized(),
		(-current_normal - forward).normalized(),
		(-current_normal + right).normalized(),
		(-current_normal - right).normalized(),
		forward,
		-forward,
		right,
		-right
	]

	for direction in directions:
		var to: Vector3 = ray_origin + direction * probe_distance
		var query := PhysicsRayQueryParameters3D.create(ray_origin, to, tree_collision_mask, [get_rid()])
		query.collide_with_areas = false

		var result := space.intersect_ray(query)
		if result.is_empty():
			continue

		var collider: Variant = result["collider"]
		if not is_node_child_of(collider, caminable_arbol):
			continue

		var hit_point: Vector3 = result["position"]
		var hit_normal: Vector3 = result["normal"].normalized()
		var distance: float = global_position.distance_to(hit_point)

		if hit_normal.dot(current_normal) < -0.2:
			continue

		if distance < nearest_surface_distance:
			nearest_surface_distance = distance
			best_normal = hit_normal
			best_point = hit_point
			surface_detected = true

	if surface_detected:
		_nearby_face_found = false
		_nearby_face_dist = INF
		nearest_surface_point = best_point
		nearest_surface_normal = best_normal
		if nearest_surface_distance <= attraction_distance and _jump_detach_timer <= 0.0:
			target_normal = nearest_surface_normal

		var effective_ground_dist: float = maxf(ground_distance, 0.35) if is_hanging_upside_down() else ground_distance
		is_grounded = (nearest_surface_distance <= effective_ground_dist) and (_jump_detach_timer <= 0.0)

		if is_hanging_upside_down() and _jump_detach_timer <= 0.0 and nearest_surface_distance > ground_distance and nearest_surface_distance <= 0.65:
			var to_surf: Vector3 = nearest_surface_point - global_position
			if to_surf.length_squared() > 0.0001:
				var pull_dir: Vector3 = to_surf.normalized()
				if velocity.dot(pull_dir) >= -0.2:
					var snap_speed: float = clampf((nearest_surface_distance - ground_distance) * 6.0, 0.0, 3.0)
					if velocity.dot(pull_dir) < snap_speed:
						velocity = velocity.slide(pull_dir) + pull_dir * snap_speed

		if is_grounded and _jump_detach_timer <= 0.0 and _jump_show_timer <= 0.0 and _just_jumped_grace_timer <= 0.0:
			jump_count = 0
	else:
		is_grounded = false
		_precalculate_nearby_tree_face(space, forward, right)
		if _nearby_face_found and _jump_detach_timer <= 0.0:
			target_normal = _nearby_face_normal


# ==========================================
# SALTO ÚNICO VARIABLE CON COYOTE TIME
# ==========================================

func _is_jump_just_pressed() -> bool:
	if InputMap.has_action("jump") and Input.is_action_just_pressed("jump"):
		return true
	return Input.is_action_just_pressed("ui_accept")


func _is_jump_pressed() -> bool:
	if InputMap.has_action("jump") and Input.is_action_pressed("jump"):
		return true
	return Input.is_action_pressed("ui_accept")


func handle_jump(delta: float) -> void:
	var jump_pressed := _is_jump_just_pressed()
	var jump_held := _is_jump_pressed()

	if jump_pressed:
		var hanging := is_hanging_upside_down()
		var max_jump_dist := 2.4 if hanging else 1.25
		var has_surf: bool = surface_detected and nearest_surface_distance <= max_jump_dist
		var has_near: bool = hanging and _nearby_face_found and _nearby_face_dist <= max_jump_dist
		var can_coyote: bool = _coyote_timer > 0.0 and _jump_stage == 0
		var close_to_surface: bool = has_surf or has_near or can_coyote

		if close_to_surface and jump_count < MAX_JUMPS:
			var jump_dir := current_normal.normalized()
			if jump_dir.length_squared() < 0.0001:
				jump_dir = Vector3.UP

			var tangential_vel: Vector3 = velocity.slide(jump_dir)
			velocity = tangential_vel + (jump_dir * jump_velocity)
			is_grounded = false
			jump_count = 1
			_coyote_timer = 0.0
			_jump_detach_timer = maxf(_jump_detach_timer, 0.25)
			_start_jump_flow(jump_dir)
			print("  [¡ÉXITO!] Salto ejecutado | Hang: ", hanging, " | jump_dir: ", jump_dir, " | vel: ", jump_velocity)
		else:
			print("  [¡BLOQUEADO!] jump_count = ", jump_count, " | surf = ", surface_detected, " | dist = ", nearest_surface_distance, " | coyote = ", _coyote_timer)

	if _jump_hold_timer > 0.0 and not is_grounded:
		if jump_held and not _jump_button_released_early:
			_jump_hold_timer -= delta
			velocity += _jump_up_dir * variable_jump_hold_boost * delta
		else:
			_jump_hold_timer = 0.0
			_jump_button_released_early = true
			var vel_up := velocity.dot(_jump_up_dir)
			if vel_up > 0.0:
				velocity -= _jump_up_dir * (vel_up * (1.0 - variable_jump_cut_multiplier))


# ==========================================
# MOVIMIENTO PROGRESIVO (JOYSTICK ANALÓGICO / WASD)
# ==========================================

func apply_movement(delta: float) -> void:
	var input_dir := Vector2.ZERO

	if InputMap.has_action("move_left") and InputMap.has_action("move_right"):
		input_dir.x = Input.get_axis("move_left", "move_right")
	if InputMap.has_action("move_up") and InputMap.has_action("move_down"):
		input_dir.y = Input.get_axis("move_up", "move_down")

	if input_dir.length_squared() < 0.0001:
		if Input.is_action_pressed("move_left"): input_dir.x -= 1.0
		if Input.is_action_pressed("move_right"): input_dir.x += 1.0
		if Input.is_action_pressed("move_up"): input_dir.y -= 1.0
		if Input.is_action_pressed("move_down"): input_dir.y += 1.0

	var raw_len := input_dir.length()
	_move_input_strength = clampf(raw_len, 0.0, 1.0)
	if raw_len > 1.0:
		input_dir /= raw_len

	var move_dir := Vector3.ZERO
	if _move_input_strength > 0.01:
		var flat_dir := input_dir.normalized()
		if camera:
			var cam_forward: Vector3 = -camera.global_transform.basis.z
			var cam_right: Vector3 = camera.global_transform.basis.x
			var plane_forward: Vector3 = cam_forward.slide(current_normal).normalized()
			var plane_right: Vector3 = cam_right.slide(current_normal).normalized()
			move_dir = (plane_right * flat_dir.x - plane_forward * flat_dir.y).normalized()
		else:
			var forward: Vector3 = global_transform.basis.z.slide(current_normal).normalized()
			var right: Vector3 = normal_cross_safe(current_normal, forward)
			move_dir = (right * flat_dir.x - forward * flat_dir.y).normalized()

	if move_dir != Vector3.ZERO:
		last_move_dir = move_dir

	var spin_speed_scale := air_spin_tangential_retention if _is_air_spinning else 1.0
	var top_ground_speed := base_speed
	match _locomotion_tier:
		2:
			top_ground_speed = fast_run_speed
		1:
			top_ground_speed = run_speed
		_:
			top_ground_speed = base_speed

	var active_speed_cap := _roll_boost_speed if is_rolling else top_ground_speed
	var current_active_speed: float = active_speed_cap * spin_speed_scale * _move_input_strength
	var target_velocity_h: Vector3 = move_dir * current_active_speed
	var current_velocity_h: Vector3 = velocity.slide(current_normal)

	if _move_input_strength > 0.01:
		current_velocity_h = current_velocity_h.lerp(target_velocity_h, clampf(acceleration * delta, 0.0, 1.0))
	else:
		current_velocity_h = current_velocity_h.lerp(Vector3.ZERO, clampf(18.0 * delta, 0.0, 1.0))

	var vertical_velocity: Vector3 = velocity.project(current_normal)
	velocity = current_velocity_h + vertical_velocity


# ==========================================
# ACCIONES DE JUEGO
# ==========================================

func handle_gameplay_actions() -> void:
	if _is_stand_up_just_pressed():
		if is_rolling:
			is_rolling = false
			_roll_held_time = 0.0
			_roll_boost_speed = 0.0
			_last_anim_state = &""
			_travel_to(anim_idle, true, true, false)

	if _is_roll_held() and not is_rolling:
		is_rolling = true
		_roll_held_time = 0.0
		_roll_boost_speed = roll_start_speed
		_travel_to(anim_roll_start, false, true, false)

	_handle_tail_grab_and_throw()

	var dash_input := Vector2.ZERO
	if dash_cooldown <= 0.0:
		if InputMap.has_action("dash_right") and Input.is_action_just_pressed("dash_right"): dash_input = Vector2(1.0, 0.0)
		elif InputMap.has_action("dash_left") and Input.is_action_just_pressed("dash_left"): dash_input = Vector2(-1.0, 0.0)
		elif InputMap.has_action("dash_down") and Input.is_action_just_pressed("dash_down"): dash_input = Vector2(0.0, 1.0)
		elif InputMap.has_action("dash_up") and Input.is_action_just_pressed("dash_up"): dash_input = Vector2(0.0, -1.0)

		if dash_input != Vector2.ZERO:
			var cam_forward: Vector3 = -camera.global_transform.basis.z if camera else Vector3.FORWARD
			var cam_right: Vector3 = camera.global_transform.basis.x if camera else Vector3.RIGHT
			var plane_f: Vector3 = cam_forward.slide(current_normal).normalized()
			var plane_r: Vector3 = cam_right.slide(current_normal).normalized()

			var dash_dir: Vector3 = (plane_r * dash_input.x - plane_f * dash_input.y).normalized()
			var effective_dash_speed := dash_speed * (air_dash_speed_multiplier if not is_grounded else 1.0)
			velocity = dash_dir * effective_dash_speed
			dash_cooldown = DASH_COOLDOWN_TIME
			dash_lock_timer = 0.25
			if _has_state(anim_dash):
				_travel_to(anim_dash, true, false, false)
			print("¡DASH EJECUTADO!")

	var threw_with_tail := is_holding_enemy and InputMap.has_action("attack_tail") and Input.is_action_just_pressed("attack_tail")
	if not threw_with_tail and InputMap.has_action("attack_tail") and Input.is_action_just_pressed("attack_tail"):
		var jump_ref_dir := (_jump_up_dir if _jump_stage > 0 else current_normal).normalized()
		var vel_along_jump_ref := velocity.dot(jump_ref_dir)
		var came_from_jump := (_jump_stage == 1 or jump_count > 0)
		var truly_in_air := (not is_grounded) and (came_from_jump or _air_timer >= air_anim_delay)

		if truly_in_air and came_from_jump:
			if not _air_spin_used_this_jump:
				_air_spin_used_this_jump = true
				_is_air_spinning = true
				_air_spin_timer = air_spin_duration
				_begin_attack_state(air_spin_duration, true)
				_jump_detach_timer = 0.0
				_jump_hold_timer = 0.0

				var down_from_jump := -jump_ref_dir
				if _jump_origin_pos != Vector3.ZERO:
					var to_origin := _jump_origin_pos - global_position
					if to_origin.length_squared() > 0.04:
						down_from_jump = (down_from_jump * 0.65 + to_origin.normalized() * 0.35).normalized()

				var forward_proj := last_move_dir.slide(jump_ref_dir).normalized()
				var combo_dir := (down_from_jump + forward_proj * air_spin_down_forward_mix).normalized()

				var drop_mag := absf(air_spin_mini_jump_velocity) + (maxf(0.0, vel_along_jump_ref) * air_spin_prev_vel_boost)
				var tangential_vel := velocity.slide(jump_ref_dir) * air_spin_tangential_retention
				velocity = tangential_vel + (combo_dir * drop_mag)

				_travel_to(anim_attack, true, false, false)
		else:
			var total_atk_time := maxf(attack_lock_duration, attack_anim_total_duration)
			_begin_attack_state(total_atk_time, not is_grounded)
			_travel_to(anim_attack, true, false, false)


# ==========================================
# ORIENTACIÓN TANGENCIAL ESTABLE EN SUPERFICIES Y COLGADO
# ==========================================

func _build_surface_basis(up: Vector3, desired_front: Vector3) -> Basis:
	var n_up: Vector3 = up.normalized()
	if n_up.length_squared() < 0.0001:
		n_up = Vector3.UP

	var front: Vector3 = desired_front.slide(n_up)
	if front.length_squared() < 0.0001:
		var ref: Vector3 = Vector3.FORWARD if absf(n_up.dot(Vector3.FORWARD)) < 0.95 else Vector3.RIGHT
		front = n_up.cross(ref).cross(n_up)
	front = front.normalized()

	if invert_model_forward:
		front = -front

	var right: Vector3 = n_up.cross(front).normalized()
	var ortho_front: Vector3 = right.cross(n_up).normalized()
	return Basis(right, n_up, ortho_front).orthonormalized()


func _apply_basis_to_node(node: Node3D, target_global_basis: Basis, delta: float) -> void:
	if not is_instance_valid(node):
		return
	node.scale = Vector3.ONE

	var parent_3d: Node3D = node.get_parent_node_3d()
	var desired_basis: Basis = target_global_basis
	if parent_3d != null:
		var parent_inv: Basis = parent_3d.global_transform.basis.orthonormalized().inverse()
		desired_basis = (parent_inv * target_global_basis).orthonormalized()

	if direct_look_rotation:
		if parent_3d != null:
			node.transform.basis = desired_basis
		else:
			node.global_transform.basis = desired_basis
		return

	if parent_3d != null:
		var cur_local: Basis = node.transform.basis.orthonormalized()
		node.transform.basis = cur_local.slerp(desired_basis, clampf(rotation_speed * delta, 0.0, 1.0)).orthonormalized()
	else:
		var cur_global: Basis = node.global_transform.basis.orthonormalized()
		node.global_transform.basis = cur_global.slerp(desired_basis, clampf(rotation_speed * delta, 0.0, 1.0)).orthonormalized()


func apply_rotation(delta: float) -> void:
	scale = Vector3.ONE

	var up: Vector3 = current_normal.normalized()
	if up.length_squared() < 0.0001:
		up = Vector3.UP

	var tangent_dir: Vector3 = last_move_dir.slide(up)
	if tangent_dir.length_squared() < 0.0001:
		tangent_dir = (-global_transform.basis.z).slide(up)
	if tangent_dir.length_squared() < 0.0001:
		var ref: Vector3 = Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.95 else Vector3.RIGHT
		tangent_dir = up.cross(ref).cross(up)
	tangent_dir = tangent_dir.normalized()

	if invert_model_forward:
		tangent_dir = -tangent_dir

	var right: Vector3 = up.cross(tangent_dir).normalized()
	var ortho_front: Vector3 = right.cross(up).normalized()
	var target_basis: Basis = Basis(right, up, -ortho_front).orthonormalized()

	if direct_look_rotation:
		global_transform.basis = target_basis
	else:
		global_transform.basis = global_transform.basis.orthonormalized().slerp(
			target_basis,
			clampf(rotation_speed * delta, 0.0, 1.0)
		).orthonormalized()

	if is_instance_valid(pivot):
		pivot.position = Vector3.ZERO
		pivot.rotation = Vector3.ZERO
		pivot.scale = Vector3.ONE


# ==========================================
# UTILIDADES
# ==========================================

func is_node_child_of(child: Node, parent: Node) -> bool:
	if parent == null:
		return false
	var current: Variant = child
	while current:
		if current == parent:
			return true
		current = current.get_parent()
	return false


func normal_cross_safe(normal: Vector3, forward: Vector3) -> Vector3:
	var right: Vector3 = normal.cross(forward)
	if right.length_squared() < 0.001:
		return Vector3.RIGHT
	return right.normalized()
