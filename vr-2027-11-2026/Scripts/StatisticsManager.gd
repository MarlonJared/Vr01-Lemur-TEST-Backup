extends Node

# ==========================================
# VARIABLES
# ==========================================

var statistics: Dictionary = {}

var elapsed_time: float = 0.0
var timer_running: bool = false


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:
	reset_statistics()


func _process(delta: float) -> void:
	if timer_running:
		elapsed_time += delta


# ==========================================
# RESET
# ==========================================

func reset_statistics() -> void:

	statistics = StatisticsConfig.PLAYER_STATS.duplicate(true)

	reset_timer()

	show_statistics()


# ==========================================
# SAPLING (COMPLETAR JUEGO) & SEEDS (5 POR NIVEL)
# ==========================================

func collect_sapling(amount: int = 1) -> void:
	if not statistics.has("sapling") or not (statistics["sapling"] is Dictionary):
		return

	var sapling_dict: Dictionary = statistics["sapling"]
	var total_val: int = int(sapling_dict.get("total", StatisticsConfig.MAX_SAPLINGS))
	var current_val: int = int(sapling_dict.get("collected", 0))
	sapling_dict["collected"] = mini(current_val + amount, total_val)

	show_statistics()


func collect_seed(amount: int = 1) -> void:
	if not statistics.has("seeds") or not (statistics["seeds"] is Dictionary):
		return

	var seeds_dict: Dictionary = statistics["seeds"]
	var total_val: int = int(seeds_dict.get("total", StatisticsConfig.MAX_SEEDS))
	var current_val: int = int(seeds_dict.get("collected", 0))
	seeds_dict["collected"] = mini(current_val + amount, total_val)

	show_statistics()


func get_seeds() -> int:
	if statistics.has("seeds") and statistics["seeds"] is Dictionary:
		var seeds_dict: Dictionary = statistics["seeds"]
		return int(seeds_dict.get("collected", 0))
	return 0


func has_all_seeds() -> bool:
	if not statistics.has("seeds") or not (statistics["seeds"] is Dictionary):
		return false
	var seeds_dict: Dictionary = statistics["seeds"]
	var total_val: int = int(seeds_dict.get("total", StatisticsConfig.MAX_SEEDS))
	return int(seeds_dict.get("collected", 0)) >= total_val


# ==========================================
# COINS SYSTEM
# ==========================================

func add_coins(amount: int = 1) -> void:

	statistics["coins"] = int(statistics["coins"]) + amount


func set_coins(amount: int) -> void:

	statistics["coins"] = amount


func get_coins() -> int:

	return int(statistics["coins"])


# ==========================================
# OBJECTIVES SYSTEM
# ==========================================

func complete_objective(objective_name: String) -> void:

	if not statistics.has(objective_name):
		push_warning("Objective not found: " + objective_name)
		return

	if not statistics[objective_name] is Dictionary:
		push_warning("Invalid objective: " + objective_name)
		return

	var obj_dict: Dictionary = statistics[objective_name]
	var target_total: int = int(obj_dict.get("total", 1))
	obj_dict["collected"] = target_total

	print("OBJECTIVE COMPLETED: ", objective_name)


func set_objective(objective_name: String, value: int) -> void:

	if not statistics.has(objective_name):
		push_warning("Objective not found: " + objective_name)
		return

	if not statistics[objective_name] is Dictionary:
		push_warning("Invalid objective: " + objective_name)
		return

	var obj_dict: Dictionary = statistics[objective_name]
	obj_dict["collected"] = value


func is_objective_completed(objective_name: String) -> bool:

	if not statistics.has(objective_name):
		return false

	if not statistics[objective_name] is Dictionary:
		return false

	var obj_dict: Dictionary = statistics[objective_name]
	var required_total: int = int(obj_dict.get("total", 1))
	return int(obj_dict.get("collected", 0)) >= required_total


# ==========================================
# HEALTH SYSTEM
# ==========================================

func take_damage() -> void:

	if int(statistics["health"]) <= 0:
		return

	statistics["health"] = int(statistics["health"]) - 1

	print("HEALTH: ", statistics["health"], "/", StatisticsConfig.MAX_HEALTH)

	if int(statistics["health"]) == 0:
		print("PLAYER DEAD")


func reset_health() -> void:

	statistics["health"] = StatisticsConfig.MAX_HEALTH


func get_health() -> int:

	return int(statistics["health"])


# ==========================================
# LEVEL COMPLETION
# ==========================================

func complete_level() -> void:

	complete_objective("sapling")

	print("LEVEL COMPLETED! | ALL SEEDS: ", has_all_seeds())


func is_level_completed() -> bool:

	return is_objective_completed("sapling")


# ==========================================
# TIMER SYSTEM
# ==========================================

func start_timer() -> void:
	timer_running = true


func pause_timer() -> void:
	timer_running = false


func reset_timer() -> void:

	elapsed_time = 0.0
	timer_running = false


func get_elapsed_time() -> float:

	return elapsed_time


func get_formatted_time() -> String:

	var total_seconds: int = int(elapsed_time)

	var minutes: int = floori(float(total_seconds) / 60.0)
	var seconds: int = total_seconds % 60

	return "%02d:%02d" % [minutes, seconds]


# ==========================================
# DEBUG DISPLAY
# ==========================================

func show_statistics() -> void:

	var sapling_dict: Dictionary = statistics["sapling"]
	var seeds_dict: Dictionary = statistics["seeds"]
	var fruits_dict: Dictionary = statistics["fruits"]
	var mushrooms_dict: Dictionary = statistics["mushrooms"]
	var instruments_dict: Dictionary = statistics["instruments"]
	var plants_dict: Dictionary = statistics["plants"]

	print("")
	print("========== PLAYER STATISTICS ==========")

	# HEALTH
	print("HEALTH: ", statistics["health"], "/", StatisticsConfig.MAX_HEALTH)

	# SAPLING
	print("SAPLING: ",
		sapling_dict["collected"], "/",
		sapling_dict["total"])

	# SEEDS
	print("SEEDS: ",
		seeds_dict["collected"], "/",
		seeds_dict["total"])

	# COINS
	print("COINS: ", statistics["coins"])

	# FRUITS
	print("FRUITS: ",
		fruits_dict["collected"], "/",
		fruits_dict["total"])

	# MUSHROOMS
	print("MUSHROOMS: ",
		mushrooms_dict["collected"], "/",
		mushrooms_dict["total"])

	# INSTRUMENTS
	print("INSTRUMENTS: ",
		instruments_dict["collected"], "/",
		instruments_dict["total"])

	# PLANTS
	print("PLANTS: ",
		plants_dict["collected"], "/",
		plants_dict["total"])

	# TIME
	print("TIME: ", get_formatted_time())

	print("=======================================")
	print("")
