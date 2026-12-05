
extends CharacterBody2D

signal lifetime_expired
signal trash_collected(total: int)
signal water_immunity_changed(is_immune: bool)

# ==========================================
# MOVEMENT AND LIFETIME
# ==========================================

@export var move_speed: float = 300.0
@export var lifetime_duration: float = 10.0

# ==========================================
# WATER IMMUNITY
# ==========================================

@export var deployment_immunity_duration: float = 2.0
@export var post_pushback_immunity_duration: float = 2.0

# ==========================================
# WAVE PUSHBACK
# ==========================================

@export var pushback_speed: float = 450.0

# ==========================================
# SPRING SETTINGS
# ==========================================

@export var spring_enabled: bool = true
@export var spring_extra_slack: float = 250.0
@export var spring_stiffness: float = 2.0
@export var spring_damping: float = 1.5
@export var spring_max_acceleration: float = 1200.0
@export var show_spring_visual: bool = true

var spring_rest_length: float = 0.0

var spring_cannon: Node2D = null
var spring_parent: Node2D = null

var spring_anchor: StaticBody2D = null
var spring_joint: DampedSpringJoint2D = null
var spring_line: Line2D = null

# ==========================================
# PLAYER STATE
# ==========================================

var lifetime_time_left: float = 0.0

var is_water_immune: bool = false
var is_being_pushed: bool = false
var lifetime_finished: bool = false
var is_stopped_for_reeling: bool = false

var immunity_time_left: float = 0.0
var pushback_time_left: float = 0.0
var pushback_direction: Vector2 = Vector2.ZERO

var collected_trash_count: int = 0


func _ready() -> void:

	add_to_group("deployed_filterbot")

	# Load purchased upgrades.
	move_speed = GameData.get_movement_speed()
	lifetime_duration = GameData.get_energy_duration()

	lifetime_time_left = lifetime_duration

	start_water_immunity(deployment_immunity_duration)

	print("Deployed FilterBot initialized!")
	print("Movement speed: ", move_speed)
	print("Lifetime: ", lifetime_duration)

	# Create the spring after Gameplay sets the bot position.
	call_deferred("create_spring_connection")


func _process(_delta: float) -> void:

	update_spring_visual()


func _physics_process(delta: float) -> void:

	if lifetime_finished or is_stopped_for_reeling:
		velocity = Vector2.ZERO
		return

	# ======================================
	# LIFETIME
	# ======================================

	lifetime_time_left -= delta

	if lifetime_time_left <= 0.0:

		lifetime_time_left = 0.0
		lifetime_finished = true
		velocity = Vector2.ZERO

		print("FilterBot lifetime expired!")

		lifetime_expired.emit()
		return

	# ======================================
	# WATER IMMUNITY
	# ======================================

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
			pushback_direction = Vector2.ZERO

			velocity = Vector2.ZERO

			start_water_immunity(
				post_pushback_immunity_duration
			)

	# ======================================
	# NORMAL PLAYER MOVEMENT
	# ======================================

	else:

		var direction := Input.get_vector(
			"move_left",
			"move_right",
			"move_up",
            "move_down"
		)

		velocity = direction * move_speed

	# Apply the spring pull without removing
	# the player's normal movement.
	apply_spring_force(delta)

	move_and_slide()


# ==========================================
# CREATE SPRING CONNECTION
# ==========================================

func create_spring_connection() -> void:

	if not spring_enabled:
		return

	if not is_inside_tree():
		return

	spring_parent = get_parent() as Node2D

	if spring_parent == null:
		push_error("Spring could not find the World node!")
		return

	# Find the cannon inside World.
	spring_cannon = spring_parent.get_node_or_null(
        "Cannon"
	) as Node2D

	if spring_cannon == null:
		push_error("Spring could not find World/Cannon!")
		return

	# Set the spring's resting distance based on
	# the bot's initial deployed position.
	var initial_distance := global_position.distance_to(
		spring_cannon.global_position
	)

	spring_rest_length = initial_distance + spring_extra_slack

	# ======================================
	# CREATE FIXED SPRING ANCHOR
	# ======================================

	spring_anchor = StaticBody2D.new()

	spring_anchor.name = "FilterBotSpringAnchor_" + str(
		get_instance_id()
	)

	# Do not let the anchor interfere with
	# normal world collision detection.
	spring_anchor.collision_layer = 0
	spring_anchor.collision_mask = 0

	spring_parent.add_child(spring_anchor)

	spring_anchor.global_position = spring_cannon.global_position

	# ======================================
	# CREATE DAMPED SPRING JOINT
	# ======================================

	spring_joint = DampedSpringJoint2D.new()

	spring_joint.name = "FilterBotSpringJoint_" + str(
		get_instance_id()
	)

	spring_parent.add_child(spring_joint)

	spring_joint.global_position = (
		spring_cannon.global_position + global_position
	) / 2.0

	spring_joint.node_a = spring_joint.get_path_to(self)
	spring_joint.node_b = spring_joint.get_path_to(spring_anchor)

	spring_joint.rest_length = spring_rest_length
	spring_joint.length = spring_rest_length + 300.0
	spring_joint.stiffness = 20.0
	spring_joint.damping = 0.8

	# ======================================
	# CREATE VISIBLE SPRING
	# ======================================

	spring_line = Line2D.new()

	spring_line.name = "VisibleSpring"
	spring_line.width = 4.0
	spring_line.default_color = Color(
		0.25,
		0.85,
		1.0,
		0.95
	)

	spring_line.antialiased = true
	spring_line.z_index = 10

	spring_parent.add_child(spring_line)

	print("Spring connection created!")
	print("Spring resting length: ", spring_rest_length)


# ==========================================
# SPRING MOVEMENT FORCE
# ==========================================

func apply_spring_force(delta: float) -> void:

	if not spring_enabled:
		return

	if not is_instance_valid(spring_cannon):
		return

	var direction_to_cannon := (
		spring_cannon.global_position - global_position
	)

	var distance := direction_to_cannon.length()

	if distance <= spring_rest_length:
		return

	var stretch := distance - spring_rest_length

	var pull_direction := direction_to_cannon.normalized()

	var radial_velocity := velocity.dot(pull_direction)

	var spring_acceleration := (
		stretch * spring_stiffness
		- radial_velocity * spring_damping
	)

	spring_acceleration = clampf(
		spring_acceleration,
		-spring_max_acceleration,
		spring_max_acceleration
	)

	velocity += pull_direction * spring_acceleration * delta


# ==========================================
# UPDATE VISIBLE SPRING
# ==========================================

func update_spring_visual() -> void:

	if not show_spring_visual:
		if is_instance_valid(spring_line):
			spring_line.hide()
		return

	if not is_instance_valid(spring_line):
		return

	if not is_instance_valid(spring_cannon):
		return

	if not is_instance_valid(spring_parent):
		return

	spring_line.show()

	var start_position := spring_parent.to_local(
		spring_cannon.global_position
	)

	var end_position := spring_parent.to_local(
		global_position
	)

	var spring_direction := end_position - start_position

	var perpendicular := Vector2(
		-spring_direction.y,
		spring_direction.x
	).normalized()

	var points := PackedVector2Array()

	var spring_coils: int = 8
	var segments: int = 64
	var coil_size: float = 12.0

	for i in range(segments + 1):

		var progress := float(i) / float(segments)

		var wave := sin(
			progress * PI * spring_coils * 2.0
		)

		var envelope := sin(progress * PI)

		var point := start_position.lerp(
			end_position,
			progress
		)

		point += perpendicular * wave * coil_size * envelope

		points.append(point)

	spring_line.points = points


# ==========================================
# WATER IMMUNITY
# ==========================================

func start_water_immunity(duration: float) -> void:

	immunity_time_left = duration
	is_water_immune = duration > 0.0

	water_immunity_changed.emit(is_water_immune)


func update_immunity(delta: float) -> void:

	if not is_water_immune:
		return

	immunity_time_left -= delta

	if immunity_time_left <= 0.0:

		immunity_time_left = 0.0
		is_water_immune = false

		water_immunity_changed.emit(false)

		print("Water immunity expired!")


# ==========================================
# WAVE PUSHBACK
# ==========================================

func apply_wave_pushback(
	direction: Vector2,
	duration: float
) -> void:

	if is_water_immune:
		return

	if is_being_pushed:
		return

	if is_stopped_for_reeling:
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


# ==========================================
# TRASH COLLECTION
# ==========================================

func collect_trash() -> void:

	if lifetime_finished or is_stopped_for_reeling:
		return

	collected_trash_count += 1

	GameData.add_trash(1)

	print(
		"Trash collected this run: ",
		collected_trash_count
	)

	print(
		"Total permanent trash: ",
		GameData.total_trash
	)

	trash_collected.emit(GameData.total_trash)


# ==========================================
# STOP FOR REELING
# ==========================================

func stop_for_reeling() -> void:

	if is_stopped_for_reeling:
		return

	is_stopped_for_reeling = true
	is_being_pushed = false

	velocity = Vector2.ZERO
	pushback_direction = Vector2.ZERO
	pushback_time_left = 0.0

	remove_spring_connection()

	print("FilterBot stopped for reeling!")


# ==========================================
# REMOVE SPRING CONNECTION
# ==========================================

func remove_spring_connection() -> void:

	if is_instance_valid(spring_joint):
		spring_joint.queue_free()

	if is_instance_valid(spring_anchor):
		spring_anchor.queue_free()

	if is_instance_valid(spring_line):
		spring_line.queue_free()

	spring_joint = null
	spring_anchor = null
	spring_line = null


# ==========================================
# RESUME MOVEMENT
# ==========================================

func resume_movement() -> void:

	if lifetime_finished:
		return

	is_stopped_for_reeling = false

	call_deferred("create_spring_connection")

	print("FilterBot movement resumed!")


func _exit_tree() -> void:

	remove_spring_connection()
