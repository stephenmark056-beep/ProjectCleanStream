

extends Node2D

const WAVE_SCENE = preload("res://Scenes/wave.tscn")

const WAVE1 = preload("res://Sprite Sheets Project CleanStream/Wave1.png")
const WAVE2 = preload("res://Sprite Sheets Project CleanStream/Wave2.png")
const WAVE3 = preload("res://Sprite Sheets Project CleanStream/Wave3.png")


var rivers: Array[Dictionary] = [
	{
		"name": "FirstRiver",
		"center": Vector2(45.0, -1403.5),
		"width": 909.952,
		"height": 510.08,
		"texture": WAVE1
	},
	{
		"name": "SecondRiver",
		"center": Vector2(44.75, -3828.25),
		"width": 909.952,
		"height": 702.72,
		"texture": WAVE2
	},
	{
		"name": "ThirdRiver",
		"center": Vector2(45.0, -6865.5),
		"width": 909.952,
		"height": 815.744,
		"texture": WAVE3
	}
]


# Spawn frequency.
@export var minimum_spawn_interval: float = 0.3
@export var maximum_spawn_interval: float = 0.8

# Wave movement.
@export var wave_speed: float = 450.0
@export var wave_pushback_duration: float = 0.6

# Horizontal spacing from river edges.
@export var edge_margin: float = 15.0

# Extra spawn area above each individual river.
@export var spawn_height_above_river: float = 400.0


func _ready() -> void:
	randomize()

	print("Independent Wave Spawner initialized!")

	spawn_waves_loop()


func spawn_waves_loop() -> void:
	while is_inside_tree():

		var wait_time: float = randf_range(
			minimum_spawn_interval,
			maximum_spawn_interval
		)

		await get_tree().create_timer(wait_time).timeout

		if not is_inside_tree():
			return

		# Each river uses its own dimensions.
		for river in rivers:
			spawn_wave_for_river(river)


func spawn_wave_for_river(river: Dictionary) -> void:

	var center: Vector2 = river["center"]
	var river_width: float = river["width"]
	var river_height: float = river["height"]

	# Calculate this river's individual horizontal boundaries.
	var left_edge: float = center.x - river_width / 2.0
	var right_edge: float = center.x + river_width / 2.0

	# Calculate this river's individual vertical boundaries.
	var top_edge: float = center.y - river_height / 2.0
	var bottom_edge: float = center.y + river_height / 2.0

	# Randomize across the entire width of this river.
	var spawn_x: float = randf_range(
		left_edge + edge_margin,
		right_edge - edge_margin
	)

	# Randomize above this river's own top edge.
	var spawn_y: float = randf_range(
		top_edge - spawn_height_above_river,
		top_edge
	)

	# Create wave.
	var wave = WAVE_SCENE.instantiate()

	add_child(wave)

	wave.move_speed = wave_speed
	wave.pushback_duration = wave_pushback_duration

	# Give the wave its own river boundary and texture.
	wave.configure(
		Vector2(spawn_x, spawn_y),
		bottom_edge,
		river["texture"]
	)

	print(
		river["name"],
		" wave spawned. X range: ",
		left_edge,
		" to ",
		right_edge,
		" | Bottom: ",
		bottom_edge
	)
