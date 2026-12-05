
extends Node


# ==========================================
# SAVE SETTINGS
# ==========================================

const SAVE_PATH = "user://game_data.cfg"

const UPGRADE_COST: int = 5


# ==========================================
# CANNON SETTINGS
# ==========================================

const BASE_CANNON_POWER: float = 1000.0
const CANNON_POWER_PER_LEVEL: float = 20.0
const MAX_CANNON_POWER: float = 2000.0
const MAX_CANNON_LEVEL: int = 5


# ==========================================
# PLAYER DATA
# ==========================================

var total_trash: int = 0


# ==========================================
# UPGRADE DATA
# ==========================================

var movement_multiplier: float = 1.0
var cannon_multiplier: float = 1.0

var movement_level: int = 0
var energy_level: int = 0
var cannon_level: int = 0


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:

	load_data()


# ==========================================
# TRASH MANAGEMENT
# ==========================================

func add_trash(amount: int) -> void:

	if amount <= 0:
		return

	total_trash += amount

	save_data()

	print("Total trash saved: ", total_trash)


# ==========================================
# PURCHASE UPGRADES
# ==========================================

func purchase_upgrade(upgrade_name: String) -> bool:

	# Check whether the upgrade exists.
	if not upgrade_name in ["movement", "energy", "cannon"]:

		push_error(
			"Invalid upgrade: " + upgrade_name
		)

		return false

	# Check Cannon maximum level.
	if upgrade_name == "cannon" and is_cannon_maxed():

		print("Cannon is already maxed!")
		return false

	# Check required trash.
	if total_trash < UPGRADE_COST:

		print("Not enough trash!")
		print("Required trash: ", UPGRADE_COST)
		print("Available trash: ", total_trash)

		return false

	# ======================================
	# APPLY UPGRADE
	# ======================================

	match upgrade_name:

		"movement":

			movement_level += 1
			movement_multiplier *= 2.0

		"energy":

			energy_level += 1

		"cannon":

			cannon_level += 1

			cannon_multiplier = (
				get_cannon_power() / BASE_CANNON_POWER
			)

	# ======================================
	# SPEND TRASH
	# ======================================

	total_trash -= UPGRADE_COST

	save_data()

	print("Upgrade purchased: ", upgrade_name)
	print("Remaining trash: ", total_trash)

	return true


# ==========================================
# MOVEMENT UPGRADE
# ==========================================

func get_movement_speed() -> float:

	return 300.0 * movement_multiplier


# ==========================================
# ENERGY UPGRADE
# ==========================================

func get_energy_duration() -> float:

	return 10.0 + energy_level * 10.0


# ==========================================
# CANNON POWER
# ==========================================

func get_cannon_power() -> float:

	var power = (
		BASE_CANNON_POWER
		+ cannon_level * CANNON_POWER_PER_LEVEL
	)

	return minf(
		power,
		MAX_CANNON_POWER
	)


func is_cannon_maxed() -> bool:

	return cannon_level >= MAX_CANNON_LEVEL


# ==========================================
# SAVE GAME
# ==========================================

func save_data() -> void:

	var config = ConfigFile.new()

	config.set_value(
		"Player",
		"total_trash",
		total_trash
	)

	config.set_value(
		"Upgrades",
		"movement_multiplier",
		movement_multiplier
	)

	config.set_value(
		"Upgrades",
		"cannon_multiplier",
		cannon_multiplier
	)

	config.set_value(
		"Levels",
		"movement_level",
		movement_level
	)

	config.set_value(
		"Levels",
		"energy_level",
		energy_level
	)

	config.set_value(
		"Levels",
		"cannon_level",
		cannon_level
	)

	var error = config.save(SAVE_PATH)

	if error != OK:

		push_error("Failed to save game data!")


# ==========================================
# LOAD GAME
# ==========================================

func load_data() -> void:

	var config = ConfigFile.new()

	var error = config.load(SAVE_PATH)

	if error != OK:

		print("No previous save data found.")
		return

	total_trash = int(
		config.get_value(
			"Player",
			"total_trash",
			0
		)
	)

	movement_multiplier = float(
		config.get_value(
			"Upgrades",
			"movement_multiplier",
			1.0
		)
	)

	movement_level = int(
		config.get_value(
			"Levels",
			"movement_level",
			0
		)
	)

	energy_level = int(
		config.get_value(
			"Levels",
			"energy_level",
			0
		)
	)

	cannon_level = int(
		config.get_value(
			"Levels",
			"cannon_level",
			0
		)
	)

	cannon_level = clampi(
		cannon_level,
		0,
		MAX_CANNON_LEVEL
	)

	movement_level = maxi(movement_level, 0)
	energy_level = maxi(energy_level, 0)
	total_trash = maxi(total_trash, 0)

	cannon_multiplier = (
		get_cannon_power() / BASE_CANNON_POWER
	)

	print("Game data loaded!")
	print("Total trash: ", total_trash)
	print("Movement level: ", movement_level)
	print("Energy level: ", energy_level)
	print("Cannon level: ", cannon_level)
	print("Cannon power: ", get_cannon_power())
