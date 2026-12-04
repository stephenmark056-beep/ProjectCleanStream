


extends CharacterBody2D

signal reached_peak(peak_position: Vector2)

@export var gravity: float = 900.0
@export var bounce_strength: float = 0.90

var is_flying: bool = false
var peak_reached: bool = false


func launch(initial_velocity: Vector2) -> void:

	velocity = initial_velocity
	is_flying = true

	print("FilterBot launched!")


func _physics_process(delta: float) -> void:

	if not is_flying or peak_reached:
		return

	# Remember the previous vertical velocity.
	var previous_velocity_y = velocity.y

	# Apply gravity.
	velocity.y += gravity * delta

	# Move and detect Border collisions.
	var collision = move_and_collide(velocity * delta)

	if collision:

		var normal = collision.get_normal()

		velocity = velocity.bounce(normal) * bounce_strength

		print("FilterBot bounced off Border!")

	# Detect the natural peak.
	if previous_velocity_y < 0.0 and velocity.y >= 0.0:

		peak_reached = true
		is_flying = false

		var final_position = global_position

		print("FilterBot reached peak height!")

		# Notify Gameplay.
		reached_peak.emit(final_position)

		# Delete the launched version.
		queue_free()
