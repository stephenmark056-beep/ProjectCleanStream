
extends Control


# ==========================================
# SCENE SETTINGS
# ==========================================

const GAMEPLAY_SCENE: String = "res://Scenes/Gameplay.tscn"


# ==========================================
# NODE REFERENCES
# ==========================================

var movement_upgrade: BaseButton = null
var energy_upgrade: BaseButton = null
var cannon_upgrade: BaseButton = null

var continue_button: BaseButton = null
var leave_button: BaseButton = null

var total_trash_label: Node = null
var upgrade_description: Node = null


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:

	print("==============================")
	print("UPGRADE MENU INITIALIZED!")
	print("LOADED SCENE: ", scene_file_path)
	print("==============================")

	find_menu_nodes()

	connect_all_buttons()

	refresh_menu()

	print("Available Trash: ", GameData.total_trash)


# ==========================================
# FIND MENU NODES
# ==========================================

func find_menu_nodes() -> void:

	movement_upgrade = find_button(["MovementUpgrade"])

	energy_upgrade = find_button(["EnergyUpgrade"])

	cannon_upgrade = find_button(["CannonUpgrade"])

	continue_button = find_button(["ContinueButton"])

	leave_button = find_button([
		"byebyeButton",
		"LeaveButton",
		"Leave"
	])

	total_trash_label = find_text_node([
		"TotalTrashLabel"
	])

	upgrade_description = find_text_node([
		"Upgrade Description",
		"UpgradeDescription"
	])

	if movement_upgrade == null:
		push_error("MovementUpgrade button was not found!")

	if energy_upgrade == null:
		push_error("EnergyUpgrade button was not found!")

	if cannon_upgrade == null:
		push_error("CannonUpgrade button was not found!")

	if continue_button == null:
		push_error("ContinueButton was not found!")

	if leave_button == null:
		push_error("byebyeButton was not found!")

	if total_trash_label == null:
		push_error("TotalTrashLabel was not found!")

	if upgrade_description == null:
		push_error("Upgrade Description was not found!")


# ==========================================
# FIND BUTTON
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

	return null


# ==========================================
# FIND LABEL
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

		push_warning(
			"Skipped missing button: " + button_description
		)

		return

	if not button.pressed.is_connected(callback):
		button.pressed.connect(callback)

	print(button_description, " button connected!")


# ==========================================
# REFRESH MENU
# ==========================================

func refresh_menu() -> void:

	update_total_trash_label()

	update_upgrade_description()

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
		+ "CURRENT SPEED: %.0f\n" % GameData.get_movement_speed()
		+ "NEXT PURCHASE COST: %d TRASH\n\n" % GameData.get_upgrade_cost("movement")

		+ "ENERGY UPGRADE\n"
		+ "LEVEL: %d\n" % GameData.energy_level
		+ "CURRENT DURATION: %.1f SECONDS\n" % GameData.get_energy_duration()
		+ "NEXT PURCHASE COST: %d TRASH\n\n" % GameData.get_upgrade_cost("energy")

		+ "CANNON UPGRADE\n"
		+ "LEVEL: %d\n" % GameData.cannon_level
		+ "CURRENT POWER: %.0f\n" % GameData.get_cannon_power()
		+ "NEXT PURCHASE COST: %d TRASH\n\n" % GameData.get_upgrade_cost("cannon")

		+ "Each upgrade has its own increasing purchase cost."
	)


# ==========================================
# UPDATE UPGRADE DESCRIPTION
# ==========================================

func update_upgrade_description() -> void:

	if not is_instance_valid(upgrade_description):
		push_warning("Upgrade Description is missing!")
		return

	var description_text = get_upgrade_description()

	if upgrade_description is Label:

		upgrade_description.text = description_text

	elif upgrade_description is RichTextLabel:

		upgrade_description.text = description_text

	upgrade_description.show()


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

	elif total_trash_label is RichTextLabel:

		total_trash_label.text = trash_text

	else:

		push_error("TotalTrashLabel must be a Label or RichTextLabel!")
		return

	total_trash_label.show()
	total_trash_label.visible = true

	print("TOTAL TRASH DISPLAYED: ", GameData.total_trash)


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
# PURCHASE SELECTED UPGRADE
# ==========================================

func purchase_selected_upgrade(upgrade_name: String) -> void:

	print("Attempting upgrade: ", upgrade_name)

	# GET THE CURRENT PRICE FOR THIS UPGRADE

	var current_cost: int = GameData.get_upgrade_cost(
		upgrade_name
	)

	if current_cost <= 0:
		show_status("INVALID UPGRADE!")
		return

	# CHECK AVAILABLE TRASH

	if GameData.total_trash < current_cost:

		show_status(
			"NOT ENOUGH TRASH! YOU NEED %d." % current_cost
		)

		return

	# CHECK CANNON MAX LEVEL

	if upgrade_name == "cannon" and GameData.is_cannon_maxed():

		show_status("CANNON IS ALREADY MAXED!")
		return

	# PURCHASE

	var purchased: bool = GameData.purchase_upgrade(
		upgrade_name
	)

	if purchased:

		show_status(
			upgrade_name.to_upper() + " UPGRADE PURCHASED!"
		)

	else:

		show_status("UPGRADE PURCHASE FAILED!")

	# REFRESH BOTH LABELS AND ALL PRICES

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
