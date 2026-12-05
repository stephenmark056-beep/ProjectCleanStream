
extends Control


# ==========================================
# SCENE SETTINGS
# ==========================================

const GAMEPLAY_SCENE: String = "res://Scenes/Gameplay.tscn"
const UPGRADE_COST: int = 5


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:

	print("Upgrade Menu initialized!")

	connect_all_buttons()
	refresh_menu()


# ==========================================
# BUTTON DESCRIPTION
# ==========================================

func get_button_description(button: Node) -> String:

	var description: String = str(button.name).to_lower()

	if button is Button:
		description += " " + button.text.to_lower()

	var parent = button.get_parent()

	while parent != null:
		description += " " + str(parent.name).to_lower()
		parent = parent.get_parent()

	return description


# ==========================================
# CHECK BUTTON DESCRIPTION
# ==========================================

func contains_any(description: String, words: Array) -> bool:

	for word in words:
		if description.contains(str(word)):
			return true

	return false


# ==========================================
# CONNECT ALL BUTTONS
# ==========================================

func connect_all_buttons() -> void:

	var found_continue := false
	var found_leave := false

	var found_movement := false
	var found_energy := false
	var found_cannon := false

	var descendants = find_children("*", "", true, false)

	for candidate in descendants:

		if not candidate is BaseButton:
			continue

		var description := get_button_description(candidate)
		var button_name := str(candidate.name).to_lower()

		# ----------------------------------
		# CONTINUE BUTTON
		# ----------------------------------

		if button_name == "continuebutton" or contains_any(
			description,
			["continue", "play", "restart", "start"]
		):

			var callback := Callable(
				self,
				"_on_play_button_pressed"
			)

			if not candidate.pressed.is_connected(callback):
				candidate.pressed.connect(callback)

			found_continue = true
			print("Continue button connected: ", candidate.name)

		# ----------------------------------
		# LEAVE BUTTON
		# ----------------------------------

		elif contains_any(
			description,
			["leave", "quit", "exit", "byebye"]
		):

			var callback := Callable(
				self,
				"_on_leave_button_pressed"
			)

			if not candidate.pressed.is_connected(callback):
				candidate.pressed.connect(callback)

			found_leave = true
			print("Leave button connected: ", candidate.name)

		# ----------------------------------
		# MOVEMENT UPGRADE
		# ----------------------------------

		elif contains_any(description, ["movement", "speed"]):

			connect_upgrade_button(candidate, "movement")
			found_movement = true

		# ----------------------------------
		# ENERGY UPGRADE
		# ----------------------------------

		elif contains_any(
			description,
			["energy", "duration", "lifetime"]
		):

			connect_upgrade_button(candidate, "energy")
			found_energy = true

		# ----------------------------------
		# CANNON UPGRADE
		# ----------------------------------

		elif contains_any(
			description,
			["cannon", "power", "launch"]
		):

			connect_upgrade_button(candidate, "cannon")
			found_cannon = true

	# ----------------------------------
	# CONNECTION REPORT
	# ----------------------------------

	if not found_continue:
		push_warning("Could not find ContinueButton!")

	if not found_leave:
		push_warning("Could not find Leave button!")

	if not found_movement:
		push_warning("Could not find Movement upgrade button!")

	if not found_energy:
		push_warning("Could not find Energy upgrade button!")

	if not found_cannon:
		push_warning("Could not find Cannon upgrade button!")


# ==========================================
# CONNECT UPGRADE BUTTON
# ==========================================

func connect_upgrade_button(
	button: BaseButton,
	upgrade_name: String
) -> void:

	var callback := Callable(
		self,
		"_on_upgrade_button_pressed"
	).bind(upgrade_name)

	if not button.pressed.is_connected(callback):
		button.pressed.connect(callback)

	print("Upgrade button connected: ", button.name)


# ==========================================
# REFRESH MENU
# ==========================================

func refresh_menu() -> void:

	update_label(
		["TrashLabel", "TotalTrashLabel", "TrashCounterLabel", "TrashAmountLabel"],
		"TOTAL TRASH: %d" % GameData.total_trash
	)

	update_label(
		["MovementLevelLabel", "MovementLabel", "MovementValueLabel"],
		"MOVEMENT LEVEL: %d" % GameData.movement_level
	)

	update_label(
		["EnergyLevelLabel", "EnergyLabel", "EnergyValueLabel"],
		"ENERGY LEVEL: %d" % GameData.energy_level
	)

	update_label(
		["CannonLevelLabel", "CannonLabel", "CannonValueLabel"],
		"CANNON LEVEL: %d" % GameData.cannon_level
	)


# ==========================================
# UPDATE LABEL
# ==========================================

func update_label(
	node_names: Array,
	new_text: String
) -> void:

	for node_name in node_names:

		var found_node = find_child(str(node_name), true, false)

		if found_node is Label:
			found_node.text = new_text
			return

		if found_node is RichTextLabel:
			found_node.text = new_text
			return


# ==========================================
# STATUS MESSAGE
# ==========================================

func show_status(message: String) -> void:

	var status_label = find_child("StatusLabel", true, false)

	if status_label is Label:
		status_label.text = message

	elif status_label is RichTextLabel:
		status_label.text = message

	print(message)


# ==========================================
# PURCHASE UPGRADE
# ==========================================

func _on_upgrade_button_pressed(upgrade_name: String) -> void:

	print("Attempting upgrade: ", upgrade_name)

	if GameData.total_trash < UPGRADE_COST:
		show_status("NOT ENOUGH TRASH! YOU NEED 5.")
		return

	if upgrade_name == "cannon" and GameData.is_cannon_maxed():
		show_status("CANNON IS ALREADY MAXED!")
		return

	var purchased: bool = GameData.purchase_upgrade(upgrade_name)

	if purchased:
		show_status(upgrade_name.to_upper() + " UPGRADE PURCHASED!")
	else:
		show_status("UPGRADE PURCHASE FAILED!")

	refresh_menu()


# ==========================================
# CONTINUE / PLAY BUTTON
# ==========================================

func _on_play_button_pressed() -> void:

	print("Continue button pressed!")

	if not ResourceLoader.exists(GAMEPLAY_SCENE):
		push_error("Gameplay scene not found: " + GAMEPLAY_SCENE)
		return

	var error = get_tree().change_scene_to_file(GAMEPLAY_SCENE)

	if error != OK:
		push_error("Could not open Gameplay! Error: " + str(error))


# ==========================================
# LEAVE BUTTON
# ==========================================

func _on_leave_button_pressed() -> void:

	print("Leave button pressed!")

	get_tree().quit()
