
extends Control


# ==========================================
# SCENE SETTINGS
# ==========================================

const GAMEPLAY_SCENE: String = "res://Scenes/Gameplay.tscn"
const UPGRADE_COST: int = 5


# ==========================================
# NODE REFERENCES
# ==========================================

var movement_upgrade: BaseButton
var energy_upgrade: BaseButton
var cannon_upgrade: BaseButton

var continue_button: BaseButton
var leave_button: BaseButton

@onready var total_trash_label: Label = get_node_or_null("TotalTrashLabel") as Label
var upgrade_description: Node


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:

	print("==============================")
	print("UPGRADE MENU INITIALIZED!")
	print("LOADED SCENE: ", get_tree().current_scene.scene_file_path)
	print("==============================")

	# FIND ALL NODES
	find_menu_nodes()

	# CONNECT BUTTONS
	connect_all_buttons()

	# DISPLAY CURRENT DATA
	refresh_menu()

	print("Available Trash: ", GameData.total_trash)


# ==========================================
# FIND MENU NODES
# ==========================================

func find_menu_nodes() -> void:

	# UPGRADE BUTTONS

	movement_upgrade = find_button(["MovementUpgrade"])
	energy_upgrade = find_button(["EnergyUpgrade"])
	cannon_upgrade = find_button(["CannonUpgrade"])

	# MENU BUTTONS

	continue_button = find_button(["ContinueButton"])

	leave_button = find_button([
		"byebyeButton",
		"LeaveButton",
		"Leave"
	])

	# TOTAL TRASH LABEL

	total_trash_label = find_text_node([
		"TotalTrashLabel"
	])

	# UPGRADE DESCRIPTION

	upgrade_description = find_text_node([
		"Upgrade Description",
		"UpgradeDescription"
	])

	# REPORT MISSING NODES

	if movement_upgrade == null:
		push_error("MovementUpgrade button was not found!")

	if energy_upgrade == null:
		push_error("EnergyUpgrade button was not found!")

	if cannon_upgrade == null:
		push_error("CannonUpgrade button was not found!")

	if continue_button == null:
		push_error("ContinueButton was not found!")

	if leave_button == null:
		push_error("Leave button was not found!")

	if total_trash_label == null:
		push_error("TotalTrashLabel was not found!")

	if upgrade_description == null:
		push_error("Upgrade Description label was not found!")


# ==========================================
# FIND BUTTON BY NODE NAME
# ==========================================

func find_button(node_names: Array) -> BaseButton:

	for node_name in node_names:

		var found_node = find_child(
			str(node_name),
			true,
			false
		)

		if found_node is BaseButton:
			return found_node

	# SEARCH BY DISPLAYED BUTTON TEXT

	var descendants = find_children("*", "", true, false)

	for candidate in descendants:

		if not candidate is Button:
			continue

		var button_text = candidate.text.to_lower()

		for node_name in node_names:

			var search_name = str(node_name).to_lower()

			if button_text.contains(search_name):
				return candidate

	return null


# ==========================================
# FIND LABEL BY NODE NAME
# ==========================================

func find_text_node(node_names: Array) -> Node:

	for node_name in node_names:

		var found_node = find_child(
			str(node_name),
			true,
			false
		)

		if found_node is Label or found_node is RichTextLabel:
			return found_node

	return null


# ==========================================
# CONNECT ALL BUTTONS
# ==========================================

func connect_all_buttons() -> void:

	connect_button(
		movement_upgrade,
		_on_movement_upgrade_pressed,
		"Movement Upgrade"
	)

	connect_button(
		energy_upgrade,
		_on_energy_upgrade_pressed,
		"Energy Upgrade"
	)

	connect_button(
		cannon_upgrade,
		_on_cannon_upgrade_pressed,
		"Cannon Upgrade"
	)

	connect_button(
		continue_button,
		_on_continue_pressed,
		"Continue"
	)

	connect_button(
		leave_button,
		_on_leave_pressed,
		"Leave"
	)


# ==========================================
# CONNECT INDIVIDUAL BUTTON
# ==========================================

func connect_button(
	button: BaseButton,
	callback: Callable,
	button_description: String
) -> void:

	if not is_instance_valid(button):
		print("Skipped missing button: ", button_description)
		return

	if not button.pressed.is_connected(callback):
		button.pressed.connect(callback)

	print(button_description, " button connected!")


# ==========================================
# REFRESH MENU
# ==========================================

func refresh_menu() -> void:

	# UPDATE BUTTON TEXT

	if is_instance_valid(movement_upgrade):
		movement_upgrade.text = "MOVEMENT SPEED - %d TRASH" % UPGRADE_COST

	if is_instance_valid(energy_upgrade):
		energy_upgrade.text = "ENERGY - %d TRASH" % UPGRADE_COST

	if is_instance_valid(cannon_upgrade):
		cannon_upgrade.text = "CANNON POWER - %d TRASH" % UPGRADE_COST

	# UPDATE TOTAL TRASH

	update_total_trash_label()

	# UPDATE UPGRADE DESCRIPTION

	if upgrade_description is Label:

		upgrade_description.text = get_upgrade_description()

	elif upgrade_description is RichTextLabel:

		upgrade_description.text = get_upgrade_description()

	print("Upgrade Menu refreshed!")


# ==========================================
# GET UPGRADE DESCRIPTION
# ==========================================

func get_upgrade_description() -> String:

	return (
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
		+ "Each purchase updates the selected upgrade."
	)


# ==========================================
# TOTAL TRASH LABEL
# ==========================================

func update_total_trash_label() -> void:

	if not is_instance_valid(total_trash_label):

		push_error("Cannot update TotalTrashLabel!")
		return

	var trash_text = "TOTAL TRASH: %d" % GameData.total_trash

	if total_trash_label is Label:

		total_trash_label.text = trash_text

	

		total_trash_label.text = trash_text

	total_trash_label.show()
	total_trash_label.visible = true

	print("TOTAL TRASH: ", GameData.total_trash)


# ==========================================
# STATUS MESSAGE
# ==========================================

func show_status(message: String) -> void:

	var status_label = find_text_node([
		"StatusLabel",
		"Status Label"
	])

	if status_label is Label:

		status_label.text = message

	elif status_label is RichTextLabel:

		status_label.text = message

	print(message)


# ==========================================
# PURCHASE UPGRADE
# ==========================================

func purchase_selected_upgrade(upgrade_name: String) -> void:

	print("Attempting upgrade: ", upgrade_name)

	if GameData.total_trash < UPGRADE_COST:

		show_status("NOT ENOUGH TRASH! YOU NEED 5.")
		return

	if upgrade_name == "cannon" and GameData.is_cannon_maxed():

		show_status("CANNON IS ALREADY MAXED!")
		return

	var purchased: bool = GameData.purchase_upgrade(
		upgrade_name
	)

	if purchased:

		show_status(
			upgrade_name.to_upper() + " UPGRADE PURCHASED!"
		)

	else:

		show_status("UPGRADE PURCHASE FAILED!")

	refresh_menu()


# ==========================================
# MOVEMENT UPGRADE
# ==========================================

func _on_movement_upgrade_pressed() -> void:

	purchase_selected_upgrade("movement")


# ==========================================
# ENERGY UPGRADE
# ==========================================

func _on_energy_upgrade_pressed() -> void:

	purchase_selected_upgrade("energy")


# ==========================================
# CANNON UPGRADE
# ==========================================

func _on_cannon_upgrade_pressed() -> void:

	purchase_selected_upgrade("cannon")


# ==========================================
# CONTINUE BUTTON
# ==========================================

func _on_continue_pressed() -> void:

	print("Continue button pressed!")

	if not ResourceLoader.exists(GAMEPLAY_SCENE):

		push_error(
			"Gameplay scene not found: " + GAMEPLAY_SCENE
		)

		return

	var error = get_tree().change_scene_to_file(
		GAMEPLAY_SCENE
	)

	if error != OK:

		push_error(
			"Could not open Gameplay! Error: " + str(error)
		)


# ==========================================
# LEAVE BUTTON
# ==========================================

func _on_leave_pressed() -> void:

	print("Leave button pressed!")

	get_tree().quit()
