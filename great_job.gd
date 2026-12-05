extends Control


const GAMEPLAY_SCENE = "res://Scenes/Gameplay.tscn"

const UPGRADE_MENU_SCENE = "res://Scenes/upgrade_menu.tscn"


func _ready() -> void:

	connect_buttons(
		["PlayButton", "RestartButton"],
		_on_play_button_pressed,
		"Play or Restart"
	)

	connect_buttons(
		["BackButton", "UpgradeButton"],
		_on_back_button_pressed,
		"Upgrade"
	)

	connect_buttons(
		["LeaveButton"],
		_on_leave_button_pressed,
		"Leave"
	)

	display_run_score()


# ==========================================
# CONNECT BUTTONS
# ==========================================

func connect_buttons(
	button_names: Array,
	callback: Callable,
	description: String
) -> void:

	var found_button: bool = false

	for button_name in button_names:

		var button = find_child(
			button_name,
			true,
			false
		)

		if button is BaseButton:

			found_button = true

			if not button.pressed.is_connected(callback):

				button.pressed.connect(callback)

	if not found_button:

		push_error(
			"GreatJob is missing its " + description + " button!"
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
# GAMEPLAY
# ==========================================

func _on_play_button_pressed() -> void:

	var error = get_tree().change_scene_to_file(
		GAMEPLAY_SCENE
	)

	if error != OK:

		push_error("Could not open Gameplay!")


# ==========================================
# UPGRADE MENU
# ==========================================

func _on_back_button_pressed() -> void:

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
