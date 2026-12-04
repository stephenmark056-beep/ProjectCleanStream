extends Control

@onready var play_button: Button = $PlayButton
@onready var leave_button: Button = $LeaveButton

func _ready():
	play_button.pressed.connect(_on_play_pressed)
	leave_button.pressed.connect(_on_leave_pressed)

	print("Main Menu Initialized")


func _on_play_pressed():
	print("Play button pressed")

	var error = get_tree().change_scene_to_file(
        "res://Scenes/Gameplay.tscn"
	)

	if error != OK:
		print("Failed to load Gameplay scene: ", error)


func _on_leave_pressed():
	print("Leave button pressed")
	get_tree().quit()
