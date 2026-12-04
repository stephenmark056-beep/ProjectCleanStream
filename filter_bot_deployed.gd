
extends CharacterBody2D

signal water_immunity_ended
signal water_immunity_changed(is_immune: bool)
signal lifetime_expired
signal trash_collected(total: int)


# MOVEMENT SETTINGS
@export var move_speed: float = 300.0


# LIFETIME SETTINGS
@export var lifetime_duration: float = 10.0


# IMMUNITY SETTINGS
@export var deployment_immunity_duration: float = 2.0
@export var post_pushback_immunity_duration: float = 2.0


# WAVE PUSHBACK SETTINGS
@export var pushback_speed: float = 450.0


# STATES
var is_water_immune: bool = true
var is_being_pushed: bool = false
var lifetime_finished: bool = false


# TIMERS
var lifetime_time_left: float = 10.0
var immunity_time_left: float = 0.0
var pushback_time_left: float = 0.0


# PUSHBACK DIRECTION
var pushback_direction: Vector2 = Vector2.ZERO


# TRASH COLLECTION
var collected_trash_count: int = 0


func _ready() -> void:
	add_to_group("deployed_filterbot")

	# APPLY PERMANENT UPGRADES
	move_speed = GameData.get_movement_speed()
	lifetime_duration = GameData.get_energy_duration()

	lifetime_time_left = lifetime_duration

	print("FilterBot Deployed!")
	print("Movement Speed: ", move_speed)
	print("Energy Duration: ", lifetime_duration)

	start_water_immunity(deployment_immunity_duration)


func _physics_process(delta: float) -> void:

	# Stop processing after lifetime expires.
	if lifetime_finished:
		return

	# UPDATE LIFETIME
	lifetime_time_left -= delta

	if lifetime_time_left <= 0.0:

		lifetime_time_left = 0.0
		lifetime_finished = true

		velocity = Vector2.ZERO
		is_being_pushed = false

		print("================================")
		print("FilterBot lifetime reached zero!")
		print("Emitting lifetime_expired signal...")
		print("================================")

		# Notify Gameplay.gd.
		lifetime_expired.emit()

		return

	# UPDATE WATER IMMUNITY
	update_immunity(delta)

	# WAVE PUSHBACK
	if is_being_pushed:

		velocity = pushback_direction * pushback_speed

		pushback_time_left -= delta

		if pushback_time_left <= 0.0:

			is_being_pushed = false
			pushback_time_left = 0.0

			velocity = Vector2.ZERO
			pushback_direction = Vector2.ZERO

			print("Wave pushback ended!")

			start_water_immunity(
				post_pushback_immunity_duration
			)

	else:

		# NORMAL PLAYER MOVEMENT
		var direction: Vector2 = Input.get_vector(
			"move_left",
			"move_right",
			"move_up",
			"move_down"
		)

		velocity = direction * move_speed

	# APPLY MOVEMENT
	move_and_slide()


# WATER IMMUNITY

func start_water_immunity(duration: float) -> void:

	immunity_time_left = duration
	is_water_immune = duration > 0.0

	water_immunity_changed.emit(is_water_immune)

	print("Water immunity activated: ", duration, " seconds")


func update_immunity(delta: float) -> void:

	if not is_water_immune:
		return

	immunity_time_left -= delta

	if immunity_time_left <= 0.0:

		immunity_time_left = 0.0
		is_water_immune = false

		print("Water immunity expired!")

		water_immunity_changed.emit(false)
		water_immunity_ended.emit()


# WAVE PUSHBACK

func apply_wave_pushback(direction: Vector2, duration: float) -> void:

	if is_water_immune:
		print("Wave ignored: FilterBot is immune!")
		return

	if is_being_pushed:
		return

	if direction.is_zero_approx():
		return

	pushback_direction = direction.normalized()
	pushback_time_left = maxf(duration, 0.0)

	if pushback_time_left <= 0.0:
		start_water_immunity(post_pushback_immunity_duration)
		return

	is_being_pushed = true

	print("FilterBot hit by wave!")
	print("Pushback duration: ", duration, " seconds")


# TRASH COLLECTION

func collect_trash() -> void:
	GameData.add_trash(1)

	collected_trash_count += 1

	print("Trash collected! Total: ", GameData.total_trash)

	trash_collected.emit(GameData.total_trash)
