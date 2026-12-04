
extends Area2D


func _ready():
	add_to_group("trash")

	# Enable detection.
	monitoring = true
	collision_mask = 1

	body_entered.connect(_on_body_entered)

	print("========== TRASH DEBUG ==========")
	print("Trash ready: ", name)
	print("Monitoring: ", monitoring)
	print("Collision Mask: ", collision_mask)

	var shape = get_node_or_null("CollisionShape2D")

	if shape == null:
		print("ERROR: Trash has no CollisionShape2D!")
	elif shape.shape == null:
		print("ERROR: Trash CollisionShape2D has no Shape assigned!")
	else:
		print("Trash collision shape is ready!")


func _on_body_entered(body: Node2D):
	print("========== BODY DETECTED ==========")
	print("Detected object: ", body.name)
	print("Object groups: ", body.get_groups())

	if body.is_in_group("deployed_filterbot"):
		print("FILTERBOT DETECTED!")

		if body.has_method("collect_trash"):
			body.collect_trash()
			queue_free()
			print("TRASH DELETED!")
		else:
			print("ERROR: FilterBot has no collect_trash() function!")
	else:
		print("Object is not in deployed_filterbot group.")
