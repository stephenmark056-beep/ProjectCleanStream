
extends Area2D

const WAVE_SCENE = preload("res://Scenes/wave.tscn")

@export var move_speed: float = 450.0
@export var pushback_duration: float = 0.6

var river_bottom_y: float = 0.0
var is_configured: bool = false
var wave_sprite: Sprite2D = null


func _ready() -> void:
	monitoring = true

	# Find a Sprite2D anywhere inside this wave scene.
	wave_sprite = find_sprite(self)

	if wave_sprite == null:
		push_error("No Sprite2D node exists inside wave.tscn!")
		return

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func find_sprite(parent: Node) -> Sprite2D:
	for child in parent.get_children():
		if child is Sprite2D:
			return child

		var found_sprite = find_sprite(child)

		if found_sprite != null:
			return found_sprite

	return null


func configure(
	spawn_position: Vector2,
	bottom_y: float,
	wave_texture: Texture2D
) -> void:

	global_position = spawn_position
	river_bottom_y = bottom_y
	is_configured = true

	if wave_sprite == null:
		wave_sprite = find_sprite(self)

	if wave_sprite == null:
		push_error("Wave scene has no Sprite2D node!")
		return

	wave_sprite.texture = wave_texture

	print("Wave texture assigned successfully!")


func _physics_process(delta: float) -> void:

	if not is_configured:
		return

	global_position.y += move_speed * delta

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

	queue_free()
