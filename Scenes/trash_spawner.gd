extends Node2D


# ==========================================
# SIGNALS
# ==========================================

signal trash_limit_reached


# ==========================================
# SCENES
# ==========================================

const TRASH_SCENE = preload(
	"res://Scenes/trash.tscn"
)


# ==========================================
# SPAWNING SETTINGS
# ==========================================

@export var spawn_interval: float = 5.0

@export var trash_per_group: int = 2

@export_range(1, 1000, 1) var max_active_trash: int = 20

@export var minimum_distance: float = 150.0


# ==========================================
# RIVER INFORMATION
# ==========================================

var rivers: Array[Dictionary] = [

	{
		"name": "FirstRiver",
		"center": Vector2(45.0, -1403.5),
		"size": Vector2(909.952, 510.08)
	},

	{
		"name": "SecondRiver",
		"center": Vector2(44.75, -3828.25),
		"size": Vector2(909.952, 702.72)
	},

	{
		"name": "ThirdRiver",
		"center": Vector2(45.0, -6865.5),
		"size": Vector2(909.952, 815.744)
	}
]


# ==========================================
# SPAWNER VARIABLES
# ==========================================

var next_river_index: int = 0

var limit_triggered: bool = false


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:

	randomize()

	print("==============================")
	print("TRASH SPAWNER INITIALIZED!")
	print("Group Size: ", trash_per_group)
	print("Spawn Interval: ", spawn_interval)
	print("Maximum Active Trash: ", max_active_trash)
	print("==============================")

	spawn_trash_group()

	spawn_loop()


# ==========================================
# SPAWN LOOP
# ==========================================

func spawn_loop() -> void:

	while is_inside_tree() and not limit_triggered:

		await get_tree().create_timer(
			spawn_interval
		).timeout

		if not is_inside_tree():
			return

		if limit_triggered:
			return

		spawn_trash_group()


# ==========================================
# SPAWN GROUP
# ==========================================

func spawn_trash_group() -> void:

	if limit_triggered:
		return

	var active_trash = get_tree().get_nodes_in_group(
		"trash"
	)

	var active_count = active_trash.size()

	if active_count >= max_active_trash:

		trigger_trash_limit()
		return

	var available_slots = max_active_trash - active_count

	var amount_to_spawn = mini(
		trash_per_group,
		available_slots
	)

	# CHOOSE NEXT RIVER.

	var river: Dictionary = rivers[next_river_index]

	next_river_index += 1

	if next_river_index >= rivers.size():

		next_river_index = 0

	var center: Vector2 = river["center"]

	var river_size: Vector2 = river["size"]

	var bounds = Rect2(
		center - river_size / 2.0,
		river_size
	)

	var spawned_count = 0

	# CREATE TRASH.

	for i in range(amount_to_spawn):

		var spawn_position = find_spawn_position(
			bounds
		)

		if spawn_position == null:

			push_warning(
				"Could not find a suitable trash spawn position."
			)

			continue

		var trash = TRASH_SCENE.instantiate()

		if not trash is Area2D:

			push_error(
				"Trash scene root must be Area2D!"
			)

			trash.free()
			continue

		add_child(trash)

		trash.global_position = spawn_position

		if trash.has_method("configure_floating"):

			trash.configure_floating(bounds)

		spawned_count += 1

	var current_count = get_tree().get_nodes_in_group(
		"trash"
	).size()

	print("==============================")
	print("RIVER: ", river["name"])
	print("TRASH SPAWNED: ", spawned_count)
	print("ACTIVE TRASH: ", current_count)
	print("==============================")

	if current_count >= max_active_trash:

		trigger_trash_limit()


# ==========================================
# FIND SAFE SPAWN POSITION
# ==========================================

func find_spawn_position(bounds: Rect2):

	var margin: float = 35.0

	for attempt in range(100):

		var candidate = Vector2(

			randf_range(
				bounds.position.x + margin,
				bounds.end.x - margin
			),

			randf_range(
				bounds.position.y + margin,
				bounds.end.y - margin
			)
		)

		var far_enough = true

		var existing_trash = get_tree().get_nodes_in_group(
			"trash"
		)

		for existing in existing_trash:

			if not is_instance_valid(existing):
				continue

			if candidate.distance_to(
				existing.global_position
			) < minimum_distance:

				far_enough = false
				break

		if far_enough:

			return candidate

	return null


# ==========================================
# TRASH LIMIT REACHED
# ==========================================

func trigger_trash_limit() -> void:

	if limit_triggered:
		return

	limit_triggered = true

	print("==============================")
	print("TRASH LIMIT REACHED!")
	print("Opening NICE TRY ending...")
	print("==============================")

	trash_limit_reached.emit()
