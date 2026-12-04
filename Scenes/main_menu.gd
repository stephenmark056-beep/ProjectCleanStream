
extends Control


# ==========================================
# BUTTON REFERENCES
# ==========================================

@onready var play_button: Button = $PlayButton
@onready var leave_button: Button = $LeaveButton


# ==========================================
# SCENE SETTINGS
# ==========================================

const GAMEPLAY_SCENE = "res://Scenes/gameplay.tscn"


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:

	play_button.pressed.connect(_on_play_pressed)
	leave_button.pressed.connect(_on_leave_pressed)

	print("Main Menu initialized!")


# ==========================================
# PLAY BUTTON
# ==========================================

func _on_play_pressed() -> void:

	print("Starting CleanStream...")

	var result = get_tree().change_scene_to_file(
		GAMEPLAY_SCENE
	)

	if result != OK:

		push_error("Failed to load Gameplay scene!")

	else:

		print("Gameplay scene loading...")


# ==========================================
# LEAVE BUTTON
# ==========================================

func _on_leave_pressed() -> void:

	print("Leaving CleanStream...")

	get_tree().quit()
