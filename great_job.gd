
extends Control


# ==========================================
# SCENE PATHS
# ==========================================

const GAMEPLAY_SCENE: String = "res://Scenes/Gameplay.tscn"

const UPGRADE_MENU_SCENE: String = "res://Scenes/UpgradeMenu.tscn"


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:

	print("==============================")
	print("GREAT JOB SCREEN INITIALIZED!")
	print("==============================")

	connect_great_job_buttons()

	display_run_score()


# ==========================================
# CONNECT BUTTONS
# ==========================================

func connect_great_job_buttons() -> void:

	# RESET BUTTON
	var reset_button = find_child("Reset", true, false)

	if reset_button is BaseButton:

		var callback = Callable(self, "_on_reset_pressed")

		if not reset_button.pressed.is_connected(callback):
			reset_button.pressed.connect(callback)

		print("Reset button connected!")

	else:
		push_error("Could not find Reset button!")


	# UPGRADE BUTTON
	var upgrade_button = find_child("Upgrade", true, false)

	if upgrade_button is BaseButton:

		var callback = Callable(self, "_on_upgrade_pressed")

		if not upgrade_button.pressed.is_connected(callback):
			upgrade_button.pressed.connect(callback)

		print("Upgrade button connected!")

	else:
		push_error("Could not find Upgrade button!")


	# LEAVE BUTTON
	var leave_button = find_child("Leave", true, false)

	if leave_button is BaseButton:

		var callback = Callable(self, "_on_leave_pressed")

		if not leave_button.pressed.is_connected(callback):
			leave_button.pressed.connect(callback)

		print("Leave button connected!")

	else:
		push_error("Could not find Leave button!")


# ==========================================
# DISPLAY RUN SCORE
# ==========================================

func display_run_score() -> void:

	var score_label = find_child(
		"RunScoreLabel",
		true,
		false
	)

	var score = int(
		Engine.get_meta("last_run_trash", 0)
	)

	if score_label is Label:

		score_label.text = "TRASH COLLECTED: %d" % score

	elif score_label is RichTextLabel:

		score_label.text = "TRASH COLLECTED: %d" % score

	print("Great Job score: ", score)


# ==========================================
# RESET BUTTON - RESTART GAMEPLAY
# ==========================================

func _on_reset_pressed() -> void:

	print("RESET BUTTON PRESSED!")

	# RESET ALL GAME PROGRESS
	GameData.reset_progress()

	# RESET PREVIOUS RUN SCORE
	Engine.set_meta("last_run_trash", 0)

	# RETURN DIRECTLY TO GAMEPLAY
	if not ResourceLoader.exists(GAMEPLAY_SCENE):

		push_error("Gameplay scene not found: " + GAMEPLAY_SCENE)
		return

	var error = get_tree().change_scene_to_file(
		GAMEPLAY_SCENE
	)

	if error != OK:

		push_error(
			"Could not restart Gameplay! Error: " + str(error)
		)

	else:

		print("Progress reset! Starting a new Gameplay session.")


# ==========================================
# UPGRADE BUTTON - KEEP PROGRESS
# ==========================================

func _on_upgrade_pressed() -> void:

	print("UPGRADE BUTTON PRESSED!")

	var error = get_tree().change_scene_to_file(
		UPGRADE_MENU_SCENE
	)

	if error != OK:

		push_error("Could not open Upgrade Menu!")

	else:

		print("Opening Upgrade Menu with saved progress.")


# ==========================================
# LEAVE BUTTON
# ==========================================

func _on_leave_pressed() -> void:

	print("LEAVE BUTTON PRESSED!")

	get_tree().quit()
