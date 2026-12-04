
extends Node


# ==========================================
# SAVE SETTINGS
# ==========================================

const SAVE_PATH = "user://game_data.cfg"
const UPGRADE_COST = 5


# ==========================================
# PLAYER CURRENCY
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
# INITIALIZATION
# ==========================================

func _ready() -> void:
	load_data()


# ==========================================
# ADD PERMANENT TRASH
# ==========================================

func add_trash(amount: int) -> void:

	if amount <= 0:
		return

	total_trash += amount
	save_data()

	print("Trash collected: ", amount)
	print("Total permanent Trash: ", total_trash)


# ==========================================
# PURCHASE UPGRADE
# ==========================================

func purchase_upgrade(upgrade_name: String) -> bool:

	print("==============================")
	print("UPGRADE REQUEST: ", upgrade_name)
	print("CURRENT TRASH: ", total_trash)
	print("UPGRADE COST: ", UPGRADE_COST)

	if total_trash < UPGRADE_COST:

		print("PURCHASE FAILED: NOT ENOUGH TRASH!")
		print("==============================")
		return false

	match upgrade_name:

		"movement":
			movement_multiplier *= 2.0
			movement_level += 1

		"energy":
			energy_level += 1

		"cannon":
			cannon_multiplier *= 2.0
			cannon_level += 1

		_:
			push_error("Unknown upgrade: " + upgrade_name)
			return false

	# Deduct Trash only after a valid upgrade.
	total_trash -= UPGRADE_COST

	save_data()

	print("PURCHASE SUCCESSFUL!")
	print("Upgrade: ", upgrade_name)
	print("Remaining Trash: ", total_trash)
	print("Movement Level: ", movement_level)
	print("Energy Level: ", energy_level)
	print("Cannon Level: ", cannon_level)
	print("==============================")

	return true


# ==========================================
# UPGRADE CALCULATIONS
# ==========================================

func get_movement_speed() -> float:

	return 300.0 * movement_multiplier


func get_energy_duration() -> float:

	return 10.0 + (energy_level * 10.0)


func get_cannon_power() -> float:

	return 1000.0 * cannon_multiplier


# ==========================================
# SAVE DATA
# ==========================================

func save_data() -> void:

	var config = ConfigFile.new()

	config.set_value(
		"collection",
		"total_trash",
		total_trash
	)

	config.set_value(
		"upgrades",
		"movement_multiplier",
		movement_multiplier
	)

	config.set_value(
		"upgrades",
		"cannon_multiplier",
		cannon_multiplier
	)

	config.set_value(
		"upgrades",
		"movement_level",
		movement_level
	)

	config.set_value(
		"upgrades",
		"energy_level",
		energy_level
	)

	config.set_value(
		"upgrades",
		"cannon_level",
		cannon_level
	)

	var error = config.save(SAVE_PATH)

	if error != OK:
		push_error("Could not save GameData!")


# ==========================================
# LOAD DATA
# ==========================================

func load_data() -> void:

	var config = ConfigFile.new()
	var error = config.load(SAVE_PATH)

	if error != OK:
		print("No previous save found. Starting fresh.")
		return

	total_trash = int(
		config.get_value("collection", "total_trash", 0)
	)

	movement_multiplier = float(
		config.get_value("upgrades", "movement_multiplier", 1.0)
	)

	cannon_multiplier = float(
		config.get_value("upgrades", "cannon_multiplier", 1.0)
	)

	movement_level = int(
		config.get_value("upgrades", "movement_level", 0)
	)

	energy_level = int(
		config.get_value("upgrades", "energy_level", 0)
	)

	cannon_level = int(
		config.get_value("upgrades", "cannon_level", 0)
	)

	print("==============================")
	print("GAME DATA LOADED!")
	print("Permanent Trash: ", total_trash)
	print("Movement Speed: ", get_movement_speed())
	print("Energy Duration: ", get_energy_duration())
	print("Cannon Power: ", get_cannon_power())
	print("==============================")
