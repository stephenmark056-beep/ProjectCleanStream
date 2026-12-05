
extends Control


# ==========================================
# NODE REFERENCES
# ==========================================

@onready var movement_upgrade: Button = $MovementUpgrade
@onready var energy_upgrade: Button = $EnergyUpgrade
@onready var cannon_upgrade: Button = $CannonUpgrade

@onready var upgrade_description: Label = $UpgradeDescription

@onready var continue_button: Button = $ContinueButton
@onready var leave_button: Button = $byebyeButton

# NEW: TOTAL TRASH LABEL
@onready var total_trash_label: Label = $TotalTrashLabel


# ==========================================
# UPGRADE SETTINGS
# ==========================================

const UPGRADE_COST: int = 5
const GAMEPLAY_SCENE: String = "res://Scenes/Gameplay.tscn"


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:

	# CONNECT UPGRADE BUTTONS
	movement_upgrade.pressed.connect(_on_movement_upgrade_pressed)
	energy_upgrade.pressed.connect(_on_energy_upgrade_pressed)
	cannon_upgrade.pressed.connect(_on_cannon_upgrade_pressed)

	# CONNECT MENU BUTTONS
	continue_button.pressed.connect(_on_continue_pressed)
	leave_button.pressed.connect(_on_leave_pressed)

	# DISPLAY CURRENT UPGRADES AND TRASH
	update_upgrade_menu()

	print("Upgrade Menu initialized!")


# ==========================================
# UPDATE UPGRADE DISPLAY
# ==========================================

func update_upgrade_menu() -> void:

	# UPDATE UPGRADE BUTTON TEXT
	movement_upgrade.text = "MOVEMENT SPEED - %d TRASH" % UPGRADE_COST
	energy_upgrade.text = "ENERGY - %d TRASH" % UPGRADE_COST
	cannon_upgrade.text = "CANNON POWER - %d TRASH" % UPGRADE_COST

	# UPDATE TOTAL TRASH LABEL
	total_trash_label.text = "TOTAL TRASH: %d" % GameData.total_trash

	# UPDATE UPGRADE INFORMATION
	upgrade_description.text = (
		"========== UPGRADE STORE ==========\n\n"
		+ "AVAILABLE TRASH: %d\n\n" % GameData.total_trash
		+ "MOVEMENT UPGRADE\n"
		+ "LEVEL: %d\n" % GameData.movement_level
		+ "CURRENT SPEED: %.0f\n\n" % GameData.get_movement_speed()
		+ "ENERGY UPGRADE\n"
		+ "LEVEL: %d\n" % GameData.energy_level
		+ "CURRENT DURATION: %.1f SECONDS\n\n" % GameData.get_energy_duration()
		+ "CANNON UPGRADE\n"
		+ "LEVEL: %d\n" % GameData.cannon_level
		+ "CURRENT POWER: %.0f\n\n" % GameData.get_cannon_power()
		+ "Each purchase doubles the selected upgrade."
	)


# ==========================================
# MOVEMENT UPGRADE
# ==========================================

func _on_movement_upgrade_pressed() -> void:

	var success = GameData.purchase_upgrade("movement")

	if success:
		show_purchase_result(
			"MOVEMENT SPEED UPGRADED!\nYour movement speed has doubled.",
			true
		)
	else:
		show_purchase_result(
			"NOT ENOUGH TRASH!\nYou need 5 Trash.",
			false
		)


# ==========================================
# ENERGY UPGRADE
# ==========================================

func _on_energy_upgrade_pressed() -> void:

	var success = GameData.purchase_upgrade("energy")

	if success:
		show_purchase_result(
			"ENERGY UPGRADED!\nYour deployment duration has doubled.",
			true
		)
	else:
		show_purchase_result(
			"NOT ENOUGH TRASH!\nYou need 5 Trash.",
			false
		)


# ==========================================
# CANNON UPGRADE
# ==========================================

func _on_cannon_upgrade_pressed() -> void:

	var success = GameData.purchase_upgrade("cannon")

	if success:
		show_purchase_result(
			"CANNON POWER UPGRADED!\nYour launch power has doubled.",
			true
		)
	else:
		show_purchase_result(
			"NOT ENOUGH TRASH!\nYou need 5 Trash.",
			false
		)


# ==========================================
# PURCHASE RESULT
# ==========================================

func show_purchase_result(message: String, success: bool) -> void:

	# REFRESH ALL DISPLAYED INFORMATION
	update_upgrade_menu()

	upgrade_description.text = message + "\n\n" + upgrade_description.text

	if success:
		print("Upgrade purchased successfully!")
	else:
		print("Not enough Trash!")


# ==========================================
# CONTINUE BUTTON
# ==========================================

func _on_continue_pressed() -> void:

	print("Continue pressed! Returning to Gameplay...")

	var error = get_tree().change_scene_to_file(GAMEPLAY_SCENE)

	if error != OK:
		print("ERROR: Could not load Gameplay scene. Error code: ", error)


# ==========================================
# LEAVE BUTTON
# ==========================================

func _on_leave_pressed() -> void:

	print("Leaving game...")

	get_tree().quit()
