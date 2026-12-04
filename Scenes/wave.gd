
extends Area2D

@export var move_speed: float = 450.0
@export var pushback_duration: float = 0.6

var river_bottom_y: float = 0.0
var is_configured: bool = false


func _ready() -> void:
	monitoring = true
	collision_mask = 1

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func configure(
	spawn_position: Vector2,
	bottom_y: float,
	wave_texture: Texture2D
) -> void:

	global_position = spawn_position
	river_bottom_y = bottom_y
	is_configured = true

	# Search for Sprite2D, including nested children.
	var sprite = find_child("Sprite2D", true, false)

	if sprite == null:
		push_error("Cannot find Sprite2D anywhere inside Wave!")
		return

	if not sprite is Sprite2D:
		push_error("The node named Sprite2D is not a Sprite2D node!")
		return

	# Assign the correct river wave texture.
	sprite.texture = wave_texture

	print("Wave texture assigned successfully!")


func _physics_process(delta: float) -> void:
	if not is_configured:
		return

	# Move the wave downward.
	global_position.y += move_speed * delta

	# Remove the wave when it reaches the river bottom.
	if global_position.y >= river_bottom_y:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("deployed_filterbot"):
		return

	print("Wave hit FilterBot!")

	if body.has_method("apply_wave_pushback"):
		body.apply_wave_pushback(
			Vector2.DOWN,
			pushback_duration
		)
	else:
		push_warning(
			"Detected FilterBot, but it has no apply_wave_pushback() method."
		)

	queue_free()
