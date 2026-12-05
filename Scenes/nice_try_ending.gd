extends Control


const UPGRADE_MENU_SCENE = "res://Scenes/upgrade_menu.tscn"


func _ready() -> void:

	connect_button(
		"UpgradeButton",
		_on_upgrade_button_pressed
	)

	connect_button(
		"LeaveButton",
		_on_leave_button_pressed
	)

	display_run_score()


# ==========================================
# CONNECT BUTTONS
# ==========================================

func connect_button(
	button_name: String,
	callback: Callable
) -> void:

	var button = find_child(
		button_name,
		true,
		false
	)

	if button is BaseButton:

		if not button.pressed.is_connected(callback):

			button.pressed.connect(callback)

	else:

		push_error(
			"NiceTry is missing button: " + button_name
		)


# ==========================================
# DISPLAY SCORE
# ==========================================

func display_run_score() -> void:

	var score_label = find_child(
		"RunScoreLabel",
		true,
		false
	)

	if score_label is Label:

		var score = int(
			Engine.get_meta("last_run_trash", 0)
		)

		score_label.text = (
			"TRASH COLLECTED: %d" % score
		)


# ==========================================
# UPGRADE MENU
# ==========================================

func _on_upgrade_button_pressed() -> void:

	var error = get_tree().change_scene_to_file(
		UPGRADE_MENU_SCENE
	)

	if error != OK:

		push_error("Could not open Upgrade Menu!")


# ==========================================
# LEAVE GAME
# ==========================================

func _on_leave_button_pressed() -> void:

	get_tree().quit()
