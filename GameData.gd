
extends Node


# ==========================================
# SAVE SETTINGS
# ==========================================

const SAVE_PATH: String = "user://game_data.cfg"


# ==========================================
# UPGRADE SETTINGS
# ==========================================

const BASE_UPGRADE_COST: int = 5

const BASE_MOVEMENT_SPEED: float = 300.0
const BASE_ENERGY_DURATION: float = 10.0
const BASE_CANNON_POWER: float = 1000.0

const CANNON_POWER_PER_LEVEL: float = 2000.0
const MAX_CANNON_POWER: float = 10000.0
const MAX_CANNON_LEVEL: int = 5


# ==========================================
# PLAYER DATA
# ==========================================

var total_trash: int = 0


# ==========================================
# UPGRADE MULTIPLIERS
# ==========================================

var movement_multiplier: float = 1.0
var cannon_multiplier: float = 1.0


# ==========================================
# UPGRADE LEVELS
# ==========================================

var movement_level: int = 0
var energy_level: int = 0
var cannon_level: int = 0


# ==========================================
# NEXT UPGRADE PRICES
# ==========================================

var movement_upgrade_cost: int = BASE_UPGRADE_COST
var energy_upgrade_cost: int = BASE_UPGRADE_COST
var cannon_upgrade_cost: int = BASE_UPGRADE_COST


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:

	load_data()

	print("==============================")
	print("GAMEDATA INITIALIZED!")
	print("TOTAL TRASH: ", total_trash)
	print("MOVEMENT LEVEL: ", movement_level)
	print("ENERGY LEVEL: ", energy_level)
	print("CANNON LEVEL: ", cannon_level)
	print("MOVEMENT NEXT COST: ", movement_upgrade_cost)
	print("ENERGY NEXT COST: ", energy_upgrade_cost)
	print("CANNON NEXT COST: ", cannon_upgrade_cost)
	print("==============================")


# ==========================================
# ADD TRASH
# ==========================================

func add_trash(amount: int = 1) -> void:

	if amount <= 0:
		return

	total_trash += amount

	save_data()

	print("Trash added: ", amount)
	print("Total Trash: ", total_trash)


# ==========================================
# SPEND TRASH
# ==========================================

func spend_trash(amount: int) -> bool:

	if amount <= 0:
		return false

	if total_trash < amount:
		return false

	total_trash -= amount

	save_data()

	return true


# ==========================================
# GET UPGRADE PRICE
# ==========================================

func get_upgrade_cost(upgrade_name: String) -> int:

	match upgrade_name.to_lower():

		"movement":
			return movement_upgrade_cost

		"energy":
			return energy_upgrade_cost

		"cannon":
			return cannon_upgrade_cost

		_:
			push_warning("Unknown upgrade: " + upgrade_name)
			return 0


# ==========================================
# CALCULATE PRICE FROM LEVEL
# ==========================================

func calculate_upgrade_cost(level: int) -> int:

	var cost: int = BASE_UPGRADE_COST

	for i in range(maxi(level, 0)):
		cost *= 2

	return cost


# ==========================================
# PURCHASE UPGRADE
# ==========================================

func purchase_upgrade(upgrade_name: String) -> bool:

	upgrade_name = upgrade_name.to_lower()

	# CHECK VALID UPGRADE

	if not (
		upgrade_name in ["movement", "energy", "cannon"]
	):
		push_warning("Unknown upgrade: " + upgrade_name)
		return false

	# CHECK CANNON MAX LEVEL

	if upgrade_name == "cannon" and is_cannon_maxed():

		print("Cannon is already maxed!")
		return false

	# GET THIS UPGRADE'S CURRENT PRICE

	var current_cost: int = get_upgrade_cost(upgrade_name)

	if current_cost <= 0:
		return false

	# CHECK AVAILABLE TRASH

	if total_trash < current_cost:

		print("Not enough Trash!")
		print("Required: ", current_cost)
		print("Available: ", total_trash)

		return false

	# APPLY THE UPGRADE

	match upgrade_name:

		"movement":

			movement_level += 1
			movement_multiplier *= 2.0

			# DOUBLE NEXT MOVEMENT PRICE
			movement_upgrade_cost *= 2

		"energy":

			energy_level += 1

			# DOUBLE NEXT ENERGY PRICE
			energy_upgrade_cost *= 2

		"cannon":

			cannon_level += 1

			cannon_multiplier = (
				1.0 + float(cannon_level) * 0.2
			)

			# DOUBLE NEXT CANNON PRICE
			cannon_upgrade_cost *= 2

	# DEDUCT THE CURRENT PRICE

	total_trash -= current_cost

	# SAVE ALL CHANGES

	save_data()

	print("==============================")
	print("UPGRADE PURCHASED: ", upgrade_name)
	print("PRICE PAID: ", current_cost)
	print("REMAINING TRASH: ", total_trash)
	print("NEXT UPGRADE PRICE: ", get_upgrade_cost(upgrade_name))
	print("==============================")

	return true


# ==========================================
# MOVEMENT SPEED
# ==========================================

func get_movement_speed() -> float:

	return BASE_MOVEMENT_SPEED * movement_multiplier


# ==========================================
# ENERGY DURATION
# ==========================================

func get_energy_duration() -> float:

	return BASE_ENERGY_DURATION * pow(
		2.0,
		float(energy_level)
	)


# ==========================================
# CANNON POWER
# ==========================================

func get_cannon_power() -> float:

	var power: float = (
		BASE_CANNON_POWER
		+ float(cannon_level) * CANNON_POWER_PER_LEVEL
	)

	return minf(power, MAX_CANNON_POWER)


# ==========================================
# CHECK CANNON MAX LEVEL
# ==========================================

func is_cannon_maxed() -> bool:

	return cannon_level >= MAX_CANNON_LEVEL


# ==========================================
# SAVE DATA
# ==========================================

func save_data() -> void:

	var config = ConfigFile.new()

	# PLAYER DATA

	config.set_value(
		"progress",
		"total_trash",
		total_trash
	)

	# UPGRADE MULTIPLIERS

	config.set_value(
		"progress",
		"movement_multiplier",
		movement_multiplier
	)

	config.set_value(
		"progress",
		"cannon_multiplier",
		cannon_multiplier
	)

	# UPGRADE LEVELS

	config.set_value(
		"progress",
		"movement_level",
		movement_level
	)

	config.set_value(
		"progress",
		"energy_level",
		energy_level
	)

	config.set_value(
		"progress",
		"cannon_level",
		cannon_level
	)

	# NEXT UPGRADE PRICES

	config.set_value(
		"progress",
		"movement_upgrade_cost",
		movement_upgrade_cost
	)

	config.set_value(
		"progress",
		"energy_upgrade_cost",
		energy_upgrade_cost
	)

	config.set_value(
		"progress",
		"cannon_upgrade_cost",
		cannon_upgrade_cost
	)

	var error = config.save(SAVE_PATH)

	if error != OK:

		push_error(
			"Could not save GameData! Error: " + str(error)
		)

	else:

		print("GameData saved successfully!")


# ==========================================
# LOAD DATA
# ==========================================

func load_data() -> void:

	var config = ConfigFile.new()

	var error = config.load(SAVE_PATH)

	if error == ERR_FILE_NOT_FOUND:

		print("No save file found. Starting new progress.")
		return

	if error != OK:

		push_error(
			"Could not load GameData! Error: " + str(error)
		)

		return

	# PLAYER DATA

	total_trash = maxi(
		int(config.get_value("progress", "total_trash", 0)),
		0
	)

	# UPGRADE LEVELS

	movement_level = maxi(
		int(config.get_value("progress", "movement_level", 0)),
		0
	)

	energy_level = maxi(
		int(config.get_value("progress", "energy_level", 0)),
		0
	)

	cannon_level = clampi(
		int(config.get_value("progress", "cannon_level", 0)),
		0,
		MAX_CANNON_LEVEL
	)

	# MULTIPLIERS

	movement_multiplier = maxf(
		float(
			config.get_value(
				"progress",
				"movement_multiplier",
				pow(2.0, float(movement_level))
			)
		),
		1.0
	)

	cannon_multiplier = (
		1.0 + float(cannon_level) * 0.2
	)

	# LOAD PRICES
	# Older save files without these entries get
	# the next price calculated from the upgrade level.

	movement_upgrade_cost = maxi(
		int(
			config.get_value(
				"progress",
				"movement_upgrade_cost",
				calculate_upgrade_cost(movement_level)
			)
		),
		BASE_UPGRADE_COST
	)

	energy_upgrade_cost = maxi(
		int(
			config.get_value(
				"progress",
				"energy_upgrade_cost",
				calculate_upgrade_cost(energy_level)
			)
		),
		BASE_UPGRADE_COST
	)

	cannon_upgrade_cost = maxi(
		int(
			config.get_value(
				"progress",
				"cannon_upgrade_cost",
				calculate_upgrade_cost(cannon_level)
			)
		),
		BASE_UPGRADE_COST
	)

	print("GameData loaded successfully!")


# ==========================================
# RESET ALL GAME PROGRESS
# ==========================================

func reset_progress() -> void:

	# RESET TRASH

	total_trash = 0

	# RESET MULTIPLIERS

	movement_multiplier = 1.0
	cannon_multiplier = 1.0

	# RESET LEVELS

	movement_level = 0
	energy_level = 0
	cannon_level = 0

	# RESET ALL UPGRADE PRICES

	movement_upgrade_cost = BASE_UPGRADE_COST
	energy_upgrade_cost = BASE_UPGRADE_COST
	cannon_upgrade_cost = BASE_UPGRADE_COST

	# SAVE RESET DATA

	save_data()

	print("==============================")
	print("GAME PROGRESS RESET!")
	print("TRASH: ", total_trash)
	print("MOVEMENT LEVEL: ", movement_level)
	print("ENERGY LEVEL: ", energy_level)
	print("CANNON LEVEL: ", cannon_level)
	print("ALL UPGRADE PRICES RESET TO: ", BASE_UPGRADE_COST)
	print("==============================")
