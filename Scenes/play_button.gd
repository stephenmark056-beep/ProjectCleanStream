
extends Control

@onready var play_button: Button = $PlayButton
@onready var leave_button: Button = $LeaveButton

func _ready():
	play_button.pressed.connect(_on_play_pressed)
	leave_button.pressed.connect(_on_leave_pressed)


func _on_play_pressed():
	get_tree().change_scene_to_file("res://Scenes/Gameplay.tscn")


func _on_leave_pressed():
	get_tree().quit()
