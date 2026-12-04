
extends Camera2D

@export var target: Node2D
@export var follow_speed: float = 5.0


func _ready():

	make_current()


func _process(delta):

	if not is_instance_valid(target):
		return

	var weight = 1.0 - exp(-follow_speed * delta)

	global_position = global_position.lerp(
		target.global_position,
		weight
	)
