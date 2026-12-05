
extends Node2D

signal fired(spawn_position: Vector2, launch_direction: Vector2)

@export var min_aim_degrees: float = 15.0
@export var max_aim_degrees: float = 165.0

@onready var muzzle: Marker2D = $Muzzle

var space_was_pressed: bool = false


func _ready() -> void:

	if muzzle.position.length_squared() > 0.001:
		global_rotation = (
			deg_to_rad(-90.0) - muzzle.position.angle()
		)

	print("Cannon initialized!")


func _process(_delta: float) -> void:

	update_aim()

	# DETECT SPACE PRESS
	var space_is_pressed = Input.is_key_pressed(KEY_SPACE)

	if space_is_pressed and not space_was_pressed:

		fire_cannon()

	space_was_pressed = space_is_pressed


func update_aim() -> void:

	var mouse_direction = (
		get_global_mouse_position() - global_position
	)

	if mouse_direction.length_squared() < 0.001:
		return

	var mouse_angle = mouse_direction.angle()

	var minimum = deg_to_rad(-max_aim_degrees)
	var maximum = deg_to_rad(-min_aim_degrees)

	if mouse_angle < minimum or mouse_angle > maximum:
		return

	if muzzle.position.length_squared() < 0.001:
		return

	global_rotation = mouse_angle - muzzle.position.angle()


func get_launch_direction() -> Vector2:

	return (
		muzzle.global_position - global_position
	).normalized()


func fire_cannon() -> void:

	var direction = get_launch_direction()

	if direction.is_zero_approx():
		return

	fired.emit(
		muzzle.global_position,
		direction
	)

	print("Cannon fired!")
