
extends CharacterBody2D


# ==========================================
# SIGNALS
# ==========================================

signal water_immunity_ended
signal water_immunity_changed(is_immune: bool)
signal lifetime_expired
signal trash_collected(total: int)


# ==========================================
# MOVEMENT AND LIFETIME
# ==========================================

@export var move_speed: float = 300.0
@export var lifetime_duration: float = 10.0


# ==========================================
# WATER IMMUNITY
# ==========================================

@export var deployment_immunity_duration: float = 5.0
@export var post_pushback_immunity_duration: float = 5.0


# ==========================================
# WAVE PUSHBACK
# ==========================================

@export var pushback_speed: float = 450.0


# ==========================================
# PLAYER STATE
# ==========================================

var is_water_immune: bool = true
var is_being_pushed: bool = false
var lifetime_finished: bool = false

var lifetime_time_left: float = 10.0
var immunity_time_left: float = 0.0
var pushback_time_left: float = 0.0

var pushback_direction: Vector2 = Vector2.ZERO

var collected_trash_count: int = 0

# Local copy of the shared GameData balance.
var total_trash: int = 0


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:

	add_to_group("deployed_filterbot")

	# LOAD GAMEPLAY UPGRADES

	move_speed = GameData.get_movement_speed()

	lifetime_duration = GameData.get_energy_duration()

	# USE GAMEDATA AS THE TRASH SOURCE

	total_trash = GameData.total_trash

	# START DEPLOYMENT TIMER

	lifetime_time_left = lifetime_duration

	print("==============================")
	print("FILTERBOT DEPLOYED!")
	print("Movement speed: ", move_speed)
	print("Lifetime: ", lifetime_duration)
	print("Permanent Trash: ", total_trash)
	print("==============================")

	start_water_immunity(
		deployment_immunity_duration
	)


# ==========================================
# PHYSICS PROCESS
# ==========================================

func _physics_process(delta: float) -> void:

	if lifetime_finished:
		return

	# COUNTDOWN

	lifetime_time_left -= delta

	if lifetime_time_left <= 0.0:

		lifetime_time_left = 0.0

		lifetime_finished = true

		velocity = Vector2.ZERO

		print("FilterBot lifetime expired!")

		lifetime_expired.emit()

		return

	# UPDATE WATER IMMUNITY

	update_immunity(delta)

	# ======================================
	# WAVE PUSHBACK
	# ======================================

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

	# ======================================
	# NORMAL MOVEMENT
	# ======================================

	else:

		var direction: Vector2 = Input.get_vector(
			"move_left",
			"move_right",
			"move_up",
			"move_down"
		)

		velocity = direction * move_speed

	move_and_slide()


# ==========================================
# WATER IMMUNITY
# ==========================================

func start_water_immunity(duration: float) -> void:

	immunity_time_left = duration

	is_water_immune = duration > 0.0

	water_immunity_changed.emit(is_water_immune)

	print(
		"Water immunity activated: ",
		duration,
		" seconds"
	)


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


# ==========================================
# WAVE PUSHBACK
# ==========================================

func apply_wave_pushback(
	direction: Vector2,
	duration: float
) -> void:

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

		start_water_immunity(
			post_pushback_immunity_duration
		)

		return

	is_being_pushed = true

	print("FilterBot hit by wave!")

	print(
		"Pushback duration: ",
		duration,
		" seconds"
	)


# ==========================================
# TRASH COLLECTION
# ==========================================

func collect_trash() -> void:

	if lifetime_finished:
		return

	# INCREASE THIS DEPLOYMENT'S COLLECTION COUNT

	collected_trash_count += 1

	# ADD TRASH TO THE SHARED GAMEDATA BALANCE

	GameData.add_trash(1)

	# KEEP LOCAL TRASH VALUE SYNCHRONIZED

	total_trash = GameData.total_trash

	print("==============================")
	print(
		"Trash collected this deployment: ",
		collected_trash_count
	)

	print(
		"Permanent Trash total: ",
		GameData.total_trash
	)
	print("==============================")

	# INFORM GAMEPLAY THAT TRASH WAS COLLECTED

	trash_collected.emit(
		GameData.total_trash
	)


# ==========================================
# SYNCHRONIZE TRASH
# ==========================================

func sync_trash_from_game_data() -> void:

	total_trash = GameData.total_trash

	print(
		"Trash synchronized: ",
		total_trash
	)


# ==========================================
# CLEANUP
# ==========================================

func _exit_tree() -> void:

	print("FilterBot removed from the scene.")
