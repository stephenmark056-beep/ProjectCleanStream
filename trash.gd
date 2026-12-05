
extends Area2D


var collected: bool = false


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:

	add_to_group("trash")

	monitoring = true
	monitorable = true

	# Detect bodies on every collision layer.
	for layer_number in range(1, 33):

		set_collision_mask_value(
			layer_number,
			true
		)

	# Make sure trash collision shapes are enabled.
	var collision_shapes = find_children(
		"*",
		"CollisionShape2D",
		true,
		false
	)

	var collision_polygons = find_children(
		"*",
		"CollisionPolygon2D",
		true,
		false
	)

	for shape in collision_shapes:

		shape.disabled = false

	for polygon in collision_polygons:

		polygon.disabled = false

	if collision_shapes.is_empty() and collision_polygons.is_empty():

		push_error(
			"Trash has no CollisionShape2D or CollisionPolygon2D!"
		)

	if not body_entered.is_connected(_on_body_entered):

		body_entered.connect(_on_body_entered)

	print("TRASH AREA READY: ", name)
	print("Trash collision mask enabled on all layers!")


# ==========================================
# CONTINUOUS OVERLAP DETECTION
# ==========================================

func _physics_process(_delta: float) -> void:

	if collected:
		return

	var overlapping_bodies = get_overlapping_bodies()

	for body in overlapping_bodies:

		if try_collect(body):
			return


# ==========================================
# BODY ENTERED
# ==========================================

func _on_body_entered(body: Node2D) -> void:

	try_collect(body)


# ==========================================
# COLLECT AND DELETE TRASH
# ==========================================

func try_collect(body: Node2D) -> bool:

	if collected:
		return false

	if not is_instance_valid(body):
		return false

	if not body.has_method("collect_trash"):
		return false

	# Mark collected immediately so the same
	# trash cannot award multiple points.

	collected = true

	print("TRASH COLLECTED BY: ", body.name)

	# Disable further detection.
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)

	# Disable all of this trash's collision shapes.
	var collision_shapes = find_children(
		"*",
		"CollisionShape2D",
		true,
		false
	)

	var collision_polygons = find_children(
		"*",
		"CollisionPolygon2D",
		true,
		false
	)

	for shape in collision_shapes:

		shape.set_deferred("disabled", true)

	for polygon in collision_polygons:

		polygon.set_deferred("disabled", true)

	# Award exactly one trash to the FilterBot.
	body.call("collect_trash")

	# Hide immediately and delete the entire node
	# together with all its children.
	hide()
	queue_free()

	print("TRASH DELETED: ", name)

	return true
