
extends Area2D

var collected: bool = false


func _ready() -> void:

	add_to_group("trash")

	monitoring = true
	monitorable = true

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	print("TRASH AREA READY: ", name)

	var collision_shape = get_node_or_null("CollisionShape2D")

	if collision_shape == null:
		push_error("Trash is missing its CollisionShape2D!")


func _on_body_entered(body: Node2D) -> void:

	print("TRASH BODY ENTERED BY: ", body.name)

	if collected:
		return

	if not body.has_method("collect_trash"):
		print("This body cannot collect trash: ", body.name)
		return

	collected = true

	print("COLLECTING TRASH: ", name)

	set_deferred("monitoring", false)

	body.call("collect_trash")

	queue_free()

	print("TRASH REMOVED!")
