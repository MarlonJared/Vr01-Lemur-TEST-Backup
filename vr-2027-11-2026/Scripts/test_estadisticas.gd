extends Node3D

var last_second: int = -1


func _ready() -> void:

	print("========== STARTING DEBUG TEST ==========")

	# RESET
	StatisticsManager.reset_statistics()

	# COINS
	StatisticsManager.add_coins(15)

	# SECONDARY MISSIONS
	StatisticsManager.complete_objective("fruits")
	StatisticsManager.complete_objective("mushrooms")
	StatisticsManager.complete_objective("plants")

	# INSTRUMENTS
	StatisticsManager.complete_objective("instruments")

	# HEALTH
	StatisticsManager.take_damage()

	# LEVEL COMPLETION
	StatisticsManager.complete_level()

	# TIMER
	StatisticsManager.start_timer()

	# DISPLAY
	StatisticsManager.show_statistics()

	print("========== DEBUG TEST STARTED ==========")


func _process(_delta: float) -> void:

	var current_second: int = int(StatisticsManager.elapsed_time)

	if current_second != last_second:

		last_second = current_second

		print("TIME: ", StatisticsManager.get_formatted_time())
