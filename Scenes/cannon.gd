

extends Node2D

signal fired(spawn_position: Vector2, launch_direction: Vector2)

@export var min_aim_degrees: float = 15.0
@export var max_aim_degrees: float = 165.0

@onready var cannon_sprite: Sprite2D = $Cannon
@onready var muzzle: Marker2D = $Muzzle


func _ready() -> void:

	# Make the barrel initially point upward.
	if muzzle.position.length_squared() > 0.001:
		global_rotation = (
			deg_to_rad(-90.0) - muzzle.position.angle()
		)

	print("Cannon initialized!")


func _process(_delta: float) -> void:

	update_aim()

	# FIRE USING SPACE
	if Input.is_action_just_pressed("Fire"):

		var direction = get_launch_direction()

		fired.emit(
			muzzle.global_position,
			direction
		)

		print("Cannon fired!")


func update_aim() -> void:

	var mouse_direction = (
		get_global_mouse_position() - global_position
	)

	if mouse_direction.length_squared() < 0.001:
		return

	var mouse_angle = mouse_direction.angle()

	# UPPER FIRING ARC
	var minimum = deg_to_rad(-max_aim_degrees)
	var maximum = deg_to_rad(-min_aim_degrees)

	if mouse_angle < minimum or mouse_angle > maximum:
		return

	if muzzle.position.length_squared() < 0.001:
		return

	# ALIGN MUZZLE WITH MOUSE
	global_rotation = mouse_angle - muzzle.position.angle()


func get_launch_direction() -> Vector2:

	return (
		muzzle.global_position - global_position
	).normalized()
