@tool
extends AnimationTree

@export_category("Origen de Animaciones")
@export var force_rebuild_on_ready: bool = false
@export var default_xfade_time: float = 0.20
@export var ground_locomotion_xfade_time: float = 0.22
@export var attack_enter_xfade_time: float = 0.10
@export var attack_exit_xfade_time: float = 0.24
@export var attack_exit_use_at_end: bool = true
@export var run_xfade_time: float = 0.20
@export var land_xfade_time: float = 0.22
@export var jump_to_fall_xfade_time: float = 0.22

@export_category("Nombres de Nodos en el StateMachine")
@export var node_idle: StringName = &"lemur_idle_normal"
@export var node_walk: StringName = &"lemur_walk_normal"
@export var node_run: StringName = &"lemur_run_lemur"
@export var node_run_fast: StringName = &"lemur_run_lemur_fast"
@export var node_sneak_idle: StringName = &"lemur_idle_sneaking"
@export var node_sneak_walk: StringName = &"lemur_walk_sneaking"
@export var node_jump: StringName = &"lemur_jump_normal_part1"
@export var node_jump_end_correction: StringName = &"lemur_jump_normal_end_correction"
@export var node_coyote_jump: StringName = &"lemur_tail_jump_double_part2"
@export var node_fall: StringName = &"lemur_jump_normal_part2"
@export var node_attack: StringName = &"lemur_area_atack_1_attack"
@export var node_roll_start: StringName = &"lemur_rolling_loop"
@export var node_roll_infini: StringName = &"lemur_rolling_infini"
@export var node_dash: StringName = &"lemur_dash_front"
@export var node_tail_grab_idle: StringName = &"lemur_idle_tail_piching up_loop"
@export var node_throw_straight: StringName = &"lemur_throw_back"
@export var node_throw_parabolic: StringName = &"lemur_throw_front"
@export var node_throw_floor: StringName = &"lemur_jump"
@export var node_dead: StringName = &"lemur_dead"
@export var node_fall_dead: StringName = &"lemur_fall_dead"

@export_category("Búsqueda de Clips en AnimationPlayer")
@export var prefer_exact_match: bool = true
@export var debug_tree_setup: bool = false


func _ready() -> void:
	active = true
	setup_state_machine_from_player(force_rebuild_on_ready)


func setup_state_machine_from_player(force_overwrite: bool = false) -> void:
	var resolved_player := _resolve_animation_player()
	if resolved_player == null:
		push_warning("[LemurAnimationTreeSetup] No se encontró un AnimationPlayer válido asignado en 'Anim Player'.")
		return

	var available_anims := _collect_available_animations(resolved_player)
	if available_anims.is_empty():
		push_warning("[LemurAnimationTreeSetup] El AnimationPlayer no tiene animaciones disponibles.")
		return

	var sm: AnimationNodeStateMachine = null
	if tree_root is AnimationNodeStateMachine and not force_overwrite:
		sm = tree_root as AnimationNodeStateMachine
	else:
		sm = AnimationNodeStateMachine.new()
		tree_root = sm

	var desired_nodes: Array[StringName] = [
		node_idle,
		node_walk,
		node_run,
		node_run_fast,
		node_sneak_idle,
		node_sneak_walk,
		node_jump,
		node_jump_end_correction,
		node_coyote_jump,
		node_fall,
		node_attack,
		node_roll_start,
		node_roll_infini,
		node_dash,
		node_tail_grab_idle,
		node_throw_straight,
		node_throw_parabolic,
		node_throw_floor,
		node_dead,
		node_fall_dead
	]

	var pos_index := 0
	for target_node_name in desired_nodes:
		if target_node_name == &"":
			continue
		var matched_anim := _find_matching_animation(target_node_name, available_anims)
		if matched_anim == &"":
			continue

		if not sm.has_node(target_node_name):
			var anim_node := AnimationNodeAnimation.new()
			anim_node.animation = matched_anim
			sm.add_node(target_node_name, anim_node, _grid_position_for_index(pos_index))
		elif force_overwrite:
			var existing := sm.get_node(target_node_name)
			if existing is AnimationNodeAnimation:
				(existing as AnimationNodeAnimation).animation = matched_anim

		pos_index += 1

	_configure_connections(sm, force_overwrite)

	if debug_tree_setup:
		print("[LemurAnimationTreeSetup] Sincronización completa. Clips: ", available_anims.size())


func _resolve_animation_player() -> AnimationPlayer:
	if anim_player != NodePath(""):
		var found := get_node_or_null(anim_player)
		if found is AnimationPlayer:
			return found as AnimationPlayer
	for child in get_children():
		if child is AnimationPlayer:
			return child as AnimationPlayer
	var parent_node := get_parent()
	if parent_node:
		for sibling in parent_node.get_children():
			if sibling is AnimationPlayer:
				return sibling as AnimationPlayer
	return null


func _collect_available_animations(player: AnimationPlayer) -> Array[StringName]:
	var result: Array[StringName] = []
	for anim_name in player.get_animation_list():
		result.append(anim_name)
	return result


func _find_matching_animation(target_node_name: StringName, available: Array[StringName]) -> StringName:
	if prefer_exact_match and available.has(target_node_name):
		return target_node_name

	var target_str := String(target_node_name).strip_edges().to_lower()
	for anim_name in available:
		if String(anim_name).strip_edges().to_lower() == target_str:
			return anim_name

	var candidates: Array[String] = []
	match target_node_name:
		node_idle:
			candidates = ["lemur_idle_normal_loop", "lemur_idle_normal", "idle_normal"]
		node_walk:
			candidates = ["lemur_walk_normal", "walk_normal"]
		node_run:
			candidates = ["lemur_run_lemur", "run_lemur"]
		node_run_fast:
			candidates = ["lemur_run_lemur_fast", "run_lemur_fast"]
		node_sneak_idle:
			candidates = ["lemur_idle_sneaking_loop", "lemur_idle_sneaking", "idle_sneaking"]
		node_sneak_walk:
			candidates = ["lemur_walk_sneaking", "walk_sneaking"]
		node_jump:
			candidates = ["lemur_jump_normal_part1", "jump_normal_part1"]
		node_jump_end_correction:
			candidates = ["lemur_jump_normal_end_correction", "jump_normal_end_correction"]
		node_coyote_jump:
			candidates = ["lemur_tail_jump_double_part2", "tail_jump_double_part2"]
		node_fall:
			candidates = ["lemur_jump_normal_part2", "lemur_jump_gravity_part1", "jump_normal_part2"]
		node_attack:
			candidates = ["lemur_area_atack_1_attack", "area_atack_1_attack"]
		node_roll_start:
			candidates = ["lemur_rolling_loop", "lemur_rolling", "rolling_loop"]
		node_roll_infini:
			candidates = ["lemur_rolling_infini", "rolling_infini"]
		node_dash:
			candidates = ["lemur_dash_front", "dash_front", "dash"]
		node_tail_grab_idle:
			candidates = ["lemur_idle_tail_piching up_loop", "tail_grab_idle_normal.", "tail_grab_idle"]
		node_throw_straight:
			candidates = ["lemur_throw_back", "throw_back"]
		node_throw_parabolic:
			candidates = ["lemur_throw_front", "throw_front"]
		node_throw_floor:
			candidates = ["lemur_jump", "lemur_throw_jump"]
		node_dead:
			candidates = ["lemur_dead", "dead"]
		node_fall_dead:
			candidates = ["lemur_fall_dead", "fall_dead"]
		_:
			candidates = [target_str]

	for cand in candidates:
		for anim_name in available:
			var a_low := String(anim_name).strip_edges().to_lower()
			if a_low == cand or a_low.begins_with(cand):
				return anim_name

	for cand in candidates:
		for anim_name in available:
			if String(anim_name).to_lower().contains(cand):
				return anim_name

	return &""


func _grid_position_for_index(idx: int) -> Vector2:
	var col := idx % 4
	var row := int(idx / 4.0)
	return Vector2(-480.0 + col * 320.0, -240.0 + row * 170.0)


func _find_transition_between(sm: AnimationNodeStateMachine, from_node: StringName, to_node: StringName) -> AnimationNodeStateMachineTransition:
	var count := sm.get_transition_count()
	for i in range(count):
		if sm.get_transition_from(i) == from_node and sm.get_transition_to(i) == to_node:
			return sm.get_transition(i)
	return null


func _connect_pair(
	sm: AnimationNodeStateMachine,
	from_node: StringName,
	to_node: StringName,
	xfade: float,
	force_overwrite: bool,
	switch_mode: AnimationNodeStateMachineTransition.SwitchMode = AnimationNodeStateMachineTransition.SWITCH_MODE_IMMEDIATE
) -> void:
	if from_node == &"" or to_node == &"":
		return
	if not sm.has_node(from_node) or not sm.has_node(to_node):
		return

	var transition_obj := _find_transition_between(sm, from_node, to_node)
	if transition_obj != null:
		if not force_overwrite:
			return
	else:
		transition_obj = AnimationNodeStateMachineTransition.new()
		sm.add_transition(from_node, to_node, transition_obj)

	transition_obj.switch_mode = switch_mode
	transition_obj.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_DISABLED
	transition_obj.xfade_time = maxf(0.0, xfade)
	transition_obj.xfade_curve = null


func _configure_connections(sm: AnimationNodeStateMachine, force_overwrite: bool) -> void:
	var ground_states: Array[StringName] = [
		node_idle,
		node_walk,
		node_run,
		node_run_fast,
		node_sneak_idle,
		node_sneak_walk,
		node_roll_start,
		node_roll_infini,
		node_tail_grab_idle
	]

	var action_states: Array[StringName] = [
		node_attack,
		node_dash,
		node_throw_straight,
		node_throw_parabolic,
		node_throw_floor
	]

	var air_states: Array[StringName] = [
		node_jump,
		node_jump_end_correction,
		node_coyote_jump,
		node_fall
	]

	for a in ground_states:
		for b in ground_states:
			if a != b:
				var xfade := run_xfade_time if (a == node_run or b == node_run or a == node_run_fast or b == node_run_fast) else ground_locomotion_xfade_time
				_connect_pair(sm, a, b, xfade, force_overwrite, AnimationNodeStateMachineTransition.SWITCH_MODE_IMMEDIATE)

	for s in ground_states:
		for air in air_states:
			_connect_pair(sm, s, air, default_xfade_time, force_overwrite)
			_connect_pair(sm, air, s, land_xfade_time, force_overwrite)
		for act in action_states:
			var enter_xf := attack_enter_xfade_time if act == node_attack else 0.12
			_connect_pair(sm, s, act, enter_xf, force_overwrite)

	_connect_pair(sm, node_jump, node_jump_end_correction, jump_to_fall_xfade_time, force_overwrite)
	_connect_pair(sm, node_jump, node_fall, jump_to_fall_xfade_time, force_overwrite)
	_connect_pair(sm, node_jump_end_correction, node_fall, jump_to_fall_xfade_time, force_overwrite)
	_connect_pair(sm, node_coyote_jump, node_jump, 0.12, force_overwrite)
	_connect_pair(sm, node_coyote_jump, node_fall, jump_to_fall_xfade_time, force_overwrite)

	for a in air_states:
		for b in air_states:
			if a != b:
				_connect_pair(sm, a, b, default_xfade_time, force_overwrite)
		for act in action_states:
			var enter_xf := attack_enter_xfade_time if act == node_attack else 0.12
			_connect_pair(sm, a, act, enter_xf, force_overwrite)

	var exit_switch_mode := (
		AnimationNodeStateMachineTransition.SWITCH_MODE_AT_END
		if attack_exit_use_at_end
		else AnimationNodeStateMachineTransition.SWITCH_MODE_IMMEDIATE
	)
	for act in action_states:
		for s in ground_states:
			var sw := exit_switch_mode if act == node_attack else AnimationNodeStateMachineTransition.SWITCH_MODE_IMMEDIATE
			_connect_pair(sm, act, s, attack_exit_xfade_time, force_overwrite, sw)
		for air in air_states:
			_connect_pair(sm, act, air, attack_exit_xfade_time, force_overwrite, AnimationNodeStateMachineTransition.SWITCH_MODE_IMMEDIATE)

	var death_states: Array[StringName] = [node_dead, node_fall_dead]
	for d in death_states:
		for s in ground_states:
			_connect_pair(sm, s, d, 0.14, force_overwrite)
		for air in air_states:
			_connect_pair(sm, air, d, 0.14, force_overwrite)
		for act in action_states:
			_connect_pair(sm, act, d, 0.14, force_overwrite)
		for other_d in death_states:
			if d != other_d:
				_connect_pair(sm, d, other_d, 0.14, force_overwrite)

	if sm.has_node(node_idle):
		var start_tr := _find_transition_between(sm, &"Start", node_idle)
		if start_tr:
			start_tr.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_ENABLED
