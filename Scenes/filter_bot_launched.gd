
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
	print("Initial velocity: ", velocity)


func _physics_process(delta: float) -> void:

	if not is_flying or peak_reached:
		return

	var previous_velocity_y = velocity.y

	# APPLY GRAVITY
	velocity.y += gravity * delta

	# MOVE AND CHECK COLLISIONS
	var collision = move_and_collide(velocity * delta)

	if collision:

		var normal = collision.get_normal()

		velocity = velocity.bounce(normal) * bounce_strength

		print("FilterBot bounced off Border!")

	# DETECT THE TOP OF THE FLIGHT
	if previous_velocity_y < 0.0 and velocity.y >= 0.0:

		peak_reached = true
		is_flying = false

		var final_position = global_position

		print("FilterBot reached peak height!")

		reached_peak.emit(final_position)

		queue_free()
