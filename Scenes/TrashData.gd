
extends CharacterBody2D

signal water_immunity_ended
signal water_immunity_changed(is_immune: bool)
signal lifetime_expired
signal trash_collected(total: int)

@export var move_speed: float = 300.0
@export var lifetime_duration: float = 10.0
@export var deployment_immunity_duration: float = 5.0
@export var post_pushback_immunity_duration: float = 5.0
@export var pushback_speed: float = 450.0

const SAVE_PATH = "user://trash_data.cfg"

var is_water_immune: bool = true
var is_being_pushed: bool = false
var lifetime_finished: bool = false

var lifetime_time_left: float = 10.0
var immunity_time_left: float = 0.0
var pushback_time_left: float = 0.0

var pushback_direction: Vector2 = Vector2.ZERO
var collected_trash_count: int = 0
var total_trash: int = 0


func _ready() -> void:
	add_to_group("deployed_filterbot")

	lifetime_time_left = lifetime_duration

	load_trash()

	print("FilterBot Deployed!")
	print("Lifetime started: ", lifetime_duration, " seconds")
	print("Permanent trash total: ", total_trash)

	start_water_immunity(deployment_immunity_duration)


func _physics_process(delta: float) -> void:
	if lifetime_finished:
		return

	lifetime_time_left -= delta

	if lifetime_time_left <= 0.0:
		lifetime_time_left = 0.0
		lifetime_finished = true
		velocity = Vector2.ZERO
		print("FilterBot lifetime expired!")
		lifetime_expired.emit()
		return

	update_immunity(delta)

	if is_being_pushed:
		velocity = pushback_direction * pushback_speed
		pushback_time_left -= delta

		if pushback_time_left <= 0.0:
			is_being_pushed = false
			pushback_time_left = 0.0
			velocity = Vector2.ZERO
			pushback_direction = Vector2.ZERO

			print("Wave pushback ended!")
			start_water_immunity(post_pushback_immunity_duration)
	else:
		var direction: Vector2 = Input.get_vector(
			"move_left",
			"move_right",
			"move_up",
			"move_down"
		)

		velocity = direction * move_speed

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
	collected_trash_count += 1

	total_trash += 1

	save_trash()

	print("Trash collected this deployment: ", collected_trash_count)
	print("Permanent trash total: ", total_trash)

	trash_collected.emit(total_trash)


# SAVE PERMANENT TRASH

func save_trash() -> void:
	var config = ConfigFile.new()

	config.set_value(
		"collection",
		"total_trash",
		total_trash
	)

	var error = config.save(SAVE_PATH)

	if error != OK:
		push_error("Failed to save trash data!")


# LOAD PERMANENT TRASH

func load_trash() -> void:
	var config = ConfigFile.new()

	var error = config.load(SAVE_PATH)

	if error == OK:
		total_trash = config.get_value(
			"collection",
			"total_trash",
			0
		)
	else:
		total_trash = 0
		save_trash()
