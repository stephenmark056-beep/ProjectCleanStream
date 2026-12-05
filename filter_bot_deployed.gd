
extends CharacterBody2D

signal lifetime_expired
signal trash_collected(total: int)
signal water_immunity_changed(is_immune: bool)
signal returned_to_cannon


# ==========================================
# MOVEMENT AND LIFETIME SETTINGS
# ==========================================

@export var move_speed: float = 300.0
@export var lifetime_duration: float = 10.0

@export var deployment_immunity_duration: float = 2.0
@export var post_pushback_immunity_duration: float = 2.0

@export var pushback_speed: float = 450.0


# ==========================================
# REELING SETTINGS
# ==========================================

@export var reel_speed: float = 1000.0
@export var reel_arrival_distance: float = 24.0

var is_reeling_to_cannon: bool = false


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

var movement_input_reported: bool = false


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:

	add_to_group("deployed_filterbot")

	var saved_speed = GameData.get_movement_speed()

	if saved_speed > 0.0:
		move_speed = saved_speed

	var saved_lifetime = GameData.get_energy_duration()

	if saved_lifetime > 0.0:
		lifetime_duration = saved_lifetime

	lifetime_time_left = lifetime_duration

	start_water_immunity(deployment_immunity_duration)

	print("Deployed FilterBot initialized!")
	print("Movement speed: ", move_speed)
	print("Lifetime: ", lifetime_duration)


# ==========================================
# VISUAL UPDATE
# ==========================================

func _process(_delta: float) -> void:

	update_spring_visual()


# ==========================================
# PHYSICS AND MOVEMENT
# ==========================================

func _physics_process(delta: float) -> void:

	# REELING TAKES PRIORITY OVER EVERYTHING.

	if is_reeling_to_cannon:

		reel_back_to_cannon(delta)
		return


	if lifetime_finished or is_stopped_for_reeling:

		velocity = Vector2.ZERO
		return


	# LIFETIME

	lifetime_time_left -= delta

	if lifetime_time_left <= 0.0:

		lifetime_time_left = 0.0
		lifetime_finished = true

		velocity = Vector2.ZERO

		print("FilterBot lifetime expired!")

		lifetime_expired.emit()
		return


	# IMMUNITY

	update_immunity(delta)


	# WAVE PUSHBACK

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


	# NORMAL MOVEMENT

	else:

		var direction = get_movement_direction()

		velocity = direction * move_speed

		if direction != Vector2.ZERO and not movement_input_reported:

			movement_input_reported = true

			print("MOVEMENT INPUT DETECTED!")
			print("Direction: ", direction)
			print("Movement speed: ", move_speed)


	# SPRING FORCE

	apply_spring_force(delta)

	move_and_slide()


# ==========================================
# MOVEMENT INPUT
# ==========================================

func get_movement_direction() -> Vector2:

	var direction := Vector2.ZERO

	var left_pressed = (
		is_action_pressed_safe("move_left", KEY_A)
		or Input.is_physical_key_pressed(KEY_LEFT)
	)

	var right_pressed = (
		is_action_pressed_safe("move_right", KEY_D)
		or Input.is_physical_key_pressed(KEY_RIGHT)
	)

	var up_pressed = (
		is_action_pressed_safe("move_up", KEY_W)
		or Input.is_physical_key_pressed(KEY_UP)
	)

	var down_pressed = (
		is_action_pressed_safe("move_down", KEY_S)
		or Input.is_physical_key_pressed(KEY_DOWN)
	)


	if left_pressed:
		direction.x -= 1.0

	if right_pressed:
		direction.x += 1.0

	if up_pressed:
		direction.y -= 1.0

	if down_pressed:
		direction.y += 1.0

	return direction.normalized()


func is_action_pressed_safe(
	action_name: String,
	keycode: Key
) -> bool:

	if InputMap.has_action(action_name):

		if Input.is_action_pressed(action_name):
			return true

	return Input.is_physical_key_pressed(keycode)


# ==========================================
# CONNECT TO CANNON
# CALLED BY GAMEPLAY.GD
# ==========================================

func setup_spring_connection(
	cannon_node: Node2D,
	parent_node: Node2D
) -> void:

	remove_spring_connection()

	spring_cannon = cannon_node
	spring_parent = parent_node

	if not is_instance_valid(spring_cannon):
		push_error("Spring could not find Cannon!")
		return

	if not is_instance_valid(spring_parent):
		push_error("Spring could not find World!")
		return


	spring_rest_length = (
		global_position.distance_to(
			spring_cannon.global_position
		) + spring_extra_slack
	)


	if not spring_enabled:
		return


	# ==========================================
	# CREATE CANNON ANCHOR
	# ==========================================

	spring_anchor = StaticBody2D.new()

	spring_anchor.name = "FilterBotSpringAnchor"

	spring_anchor.collision_layer = 0
	spring_anchor.collision_mask = 0

	spring_cannon.add_child(spring_anchor)

	spring_anchor.position = Vector2.ZERO


	# ==========================================
	# CREATE DAMPED SPRING JOINT
	# ==========================================

	spring_joint = DampedSpringJoint2D.new()

	spring_joint.name = "FilterBotSpringJoint"

	spring_parent.add_child(spring_joint)

	spring_joint.global_position = (
		spring_cannon.global_position
		+ global_position
	) / 2.0

	spring_joint.node_a = (
		spring_joint.get_path_to(self)
	)

	spring_joint.node_b = (
		spring_joint.get_path_to(spring_anchor)
	)

	spring_joint.rest_length = spring_rest_length
	spring_joint.length = spring_rest_length + 300.0

	spring_joint.stiffness = 20.0
	spring_joint.damping = 0.8


	# ==========================================
	# CREATE VISIBLE SPRING
	# ==========================================

	if show_spring_visual:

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


	print("Cannon and FilterBot spring connected!")


# ==========================================
# MANUAL SPRING FORCE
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

	velocity += (
		pull_direction
		* spring_acceleration
		* delta
	)


# ==========================================
# SPRING VISUAL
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

	var spring_coils := 8
	var segments := 64
	var coil_size := 12.0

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

		point += (
			perpendicular
			* wave
			* coil_size
			* envelope
		)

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

	if is_reeling_to_cannon:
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

	print("Trash collected: ", collected_trash_count)
	print("Total trash: ", GameData.total_trash)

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

	# KEEP THE SPRING CONNECTED!

	print("FilterBot stopped for reeling!")


# ==========================================
# START RETURNING TO CANNON
# ==========================================

func begin_reeling_to_cannon(
	cannon_node: Node2D
) -> bool:

	if is_reeling_to_cannon:
		return false

	if not is_instance_valid(cannon_node):
		push_error("Cannot reel in: Cannon is missing!")
		return false


	spring_cannon = cannon_node

	is_stopped_for_reeling = true
	is_reeling_to_cannon = true

	is_being_pushed = false

	pushback_direction = Vector2.ZERO
	pushback_time_left = 0.0

	velocity = Vector2.ZERO

	print("Spring is pulling FilterBot back to Cannon!")

	return true


# ==========================================
# REEL BACK TO CANNON
# ==========================================

func reel_back_to_cannon(delta: float) -> void:

	if not is_instance_valid(spring_cannon):

		push_error("Cannot return: Cannon no longer exists!")

		is_reeling_to_cannon = false
		return


	var target_position = spring_cannon.global_position

	var distance = global_position.distance_to(
		target_position
	)


	# ARRIVED AT CANNON

	if distance <= reel_arrival_distance:

		global_position = target_position

		velocity = Vector2.ZERO

		is_reeling_to_cannon = false

		remove_spring_connection()

		print("FilterBot returned to Cannon!")

		returned_to_cannon.emit()

		return


	# MOVE TOWARD CANNON

	global_position = global_position.move_toward(
		target_position,
		reel_speed * delta
	)

	velocity = (
		target_position - global_position
	).normalized() * reel_speed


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
	is_reeling_to_cannon = false

	if (
		is_instance_valid(spring_cannon)
		and is_instance_valid(spring_parent)
		and not is_instance_valid(spring_joint)
	):

		call_deferred(
			"setup_spring_connection",
			spring_cannon,
			spring_parent
		)

	print("FilterBot movement resumed!")


# ==========================================
# CLEANUP
# ==========================================

func _exit_tree() -> void:

	remove_spring_connection()
