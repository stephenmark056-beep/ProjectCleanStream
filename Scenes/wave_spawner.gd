
extends Node2D


# ==========================================
# WAVE SCENE
# ==========================================

const WAVE_SCENE = preload("res://Scenes/wave.tscn")


# ==========================================
# RIVER SETTINGS
# ==========================================

var rivers = [
	{
		"name": "FirstRiver",
		"center": Vector2(45.0, -1403.5),
		"width": 909.952,
		"height": 510.08,
		"texture": preload("res://Sprite Sheets Project CleanStream/Wave1.png")
	},
	{
		"name": "SecondRiver",
		"center": Vector2(44.75, -3828.25),
		"width": 909.952,
		"height": 702.72,
		"texture": preload("res://Sprite Sheets Project CleanStream/Wave2.png")
	},
	{
		"name": "ThirdRiver",
		"center": Vector2(45.0, -6865.5),
		"width": 909.952,
		"height": 815.744,
		"texture": preload("res://Sprite Sheets Project CleanStream/Wave3.png")
	}
]


# ==========================================
# WAVE BEHAVIOR
# ==========================================

@export var minimum_spawn_interval: float = 0.3
@export var maximum_spawn_interval: float = 0.8

@export var wave_speed: float = 450.0
@export var wave_pushback_duration: float = 0.6

@export var edge_margin: float = 15.0
@export var spawn_height_above_river: float = 400.0


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:
	randomize()
	spawn_waves_loop()


# ==========================================
# WAVE SPAWNING LOOP
# ==========================================

func spawn_waves_loop() -> void:

	while is_inside_tree():

		var wait_time = randf_range(
			minimum_spawn_interval,
			maximum_spawn_interval
		)

		await get_tree().create_timer(wait_time).timeout

		if not is_inside_tree():
			return

		for river in rivers:
			spawn_wave_for_river(river)


# ==========================================
# SPAWN WAVE FOR EACH RIVER
# ==========================================

func spawn_wave_for_river(river: Dictionary) -> void:

	var river_center: Vector2 = river["center"]
	var river_width: float = river["width"]
	var river_height: float = river["height"]

	var minimum_x = (
		river_center.x
		- river_width / 2.0
		+ edge_margin
	)

	var maximum_x = (
		river_center.x
		+ river_width / 2.0
		- edge_margin
	)

	var spawn_x = randf_range(minimum_x, maximum_x)

	var river_top = river_center.y - river_height / 2.0
	var river_bottom = river_center.y + river_height / 2.0

	var spawn_position = Vector2(
		spawn_x,
		river_top - spawn_height_above_river
	)

	var wave = WAVE_SCENE.instantiate()

	add_child(wave)

	wave.configure(
		spawn_position,
		river_bottom,
		river["texture"]
	)

	wave.move_speed = wave_speed
	wave.pushback_duration = wave_pushback_duration

	print(
		river["name"],
		" wave spawned. X range: ",
		minimum_x,
		" to ",
		maximum_x,
		" | Bottom: ",
		river_bottom
	)
