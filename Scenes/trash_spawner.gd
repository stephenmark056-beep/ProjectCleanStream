
extends Node2D

const TRASH_SCENE = preload("res://Scenes/trash.tscn")

@export var trash_per_river: int = 5
@export var minimum_distance: float = 180.0

# Adjust these sizes to match your actual rivers.
@export var river_size: Vector2 = Vector2(900, 700)

var river_positions: Array[Vector2] = [
	Vector2(45.0, -1403.5),
	Vector2(44.75, -3828.25),
	Vector2(45.0, -6865.5)
]


func _ready():
	randomize()

	for river_position in river_positions:
		spawn_river_trash(river_position)

	print("All river trash spawned!")


func spawn_river_trash(center: Vector2):
	var spawned_positions: Array[Vector2] = []

	var half_size = river_size / 2.0

	var min_position = center - half_size
	var max_position = center + half_size

	for i in range(trash_per_river):
		var position_found = false

		for attempt in range(200):
			var random_position = Vector2(
				randf_range(min_position.x, max_position.x),
				randf_range(min_position.y, max_position.y)
			)

			var far_enough = true

			for existing_position in spawned_positions:
				if random_position.distance_to(existing_position) < minimum_distance:
					far_enough = false
					break

			if far_enough:
				spawned_positions.append(random_position)
				position_found = true
				break

		if not position_found:
			push_warning("Could not find enough space for all trash!")
			continue

		var trash = TRASH_SCENE.instantiate()

		add_child(trash)
		trash.global_position = spawned_positions.back()

	print("Spawned ", spawned_positions.size(), " trash objects at ", center)
