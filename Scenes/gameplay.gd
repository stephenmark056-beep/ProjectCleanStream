
extends Node2D


# ==========================================
# SCENES
# ==========================================

const FILTERBOT_LAUNCHED = preload(
	"res://Scenes/filter_bot_launched.tscn"
)

const FILTERBOT_DEPLOYED = preload(
	"res://Scenes/filter_bot_deployed.tscn"
)

const UPGRADE_MENU_SCENE: String = "res://Scenes/UpgradeMenu.tscn"

const GREAT_JOB_SCENE: String = "res://Scenes/great_job.tscn"


# ==========================================
# NODE REFERENCES
# ==========================================

@onready var world: Node2D = $World
@onready var cannon: Node2D = $World/Cannon
@onready var camera: Camera2D = $Camera2D

@onready var reel_zone: Area2D = get_node_or_null(
	"World/ReelZone"
) as Area2D

@onready var deployed_timer_label: Label = (
	$HUD/DeployedTimerLabel
)

@onready var trash_counter_label: Label = (
	$HUD/TrashCounterLabel
)

@onready var reel_prompt_label = get_node_or_null(
	"HUD/ReelPromptLabel"
)


# ==========================================
# GAME SETTINGS
# ==========================================

@export var reel_in_duration: float = 1.5

# Required collected trash to win.
@export_range(1, 1000, 1) var trash_goal: int = 100


# ==========================================
# GAME VARIABLES
# ==========================================

var active_launched_bot: CharacterBody2D = null
var active_deployed_bot: CharacterBody2D = null

var waiting_for_reel_in: bool = false
var is_reeling_in: bool = false
var is_changing_scene: bool = false

var run_start_total_trash: int = 0
var collected_this_run: int = 0

var goal_reached: bool = false


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:

	print("Gameplay initialized!")

	run_start_total_trash = GameData.total_trash

	collected_this_run = 0
	goal_reached = false

	deployed_timer_label.hide()

	if reel_prompt_label != null:
		reel_prompt_label.hide()

	update_trash_counter()

	if not cannon.fired.is_connected(_on_cannon_fired):
		cannon.fired.connect(_on_cannon_fired)

	if is_instance_valid(reel_zone):

		if not reel_zone.body_entered.is_connected(
			_on_reel_zone_body_entered
		):
			reel_zone.body_entered.connect(
				_on_reel_zone_body_entered
			)

	connect_trash_spawner()

	camera.target = cannon

	print("Gameplay ready!")
	print("Trash goal: ", trash_goal)


# ==========================================
# CONNECT TRASH SPAWNER
# ==========================================

func connect_trash_spawner() -> void:

	var found_spawner := false

	var descendants = find_children("*", "", true, false)

	for candidate in descendants:

		if candidate.has_signal("trash_limit_reached"):

			var callback = Callable(
				self,
				"_on_trash_limit_reached"
			)

			if not candidate.is_connected(
				"trash_limit_reached",
				callback
			):
				candidate.connect(
					"trash_limit_reached",
					callback
				)

			found_spawner = true

			print("Trash Spawner connected!")
			break

	if not found_spawner:

		push_warning(
			"Could not find TrashSpawner with trash_limit_reached signal!"
		)


# ==========================================
# ACTIVE TRASH LIMIT
# ==========================================

func _on_trash_limit_reached() -> void:

	# This is only the active-trash spawning cap.
	# It is NOT the player's victory condition.

	print("Active trash spawning limit reached.")
	print("The player can still collect the existing trash.")


# ==========================================
# UPDATE HUD
# ==========================================

func _process(_delta: float) -> void:

	update_trash_counter()

	if is_instance_valid(active_deployed_bot):

		var time_left = active_deployed_bot.lifetime_time_left

		deployed_timer_label.text = (
			"TIME LEFT: %.1f" % time_left
		)


func update_trash_counter() -> void:

	collected_this_run = maxi(
		GameData.total_trash - run_start_total_trash,
		0
	)

	trash_counter_label.text = (
		"TRASH COLLECTED: %d/%d"
		% [collected_this_run, trash_goal]
	)


# ==========================================
# SAVE RUN SCORE
# ==========================================

func save_run_score() -> int:

	var run_score = maxi(
		GameData.total_trash - run_start_total_trash,
		0
	)

	Engine.set_meta("last_run_trash", run_score)

	print("Trash collected this run: ", run_score)

	return run_score


# ==========================================
# TRASH COLLECTION
# ==========================================


func _on_trash_collected(_total: int) -> void:

	collected_this_run = maxi(
		GameData.total_trash - run_start_total_trash,
		0
	)

	update_trash_counter()

	print(
		"TRASH COLLECTED: ",
		collected_this_run,
		"/",
		trash_goal
	)

	# CHECK WHETHER THE TRASH GOAL IS REACHED

	if collected_this_run >= trash_goal and not goal_reached:

		goal_reached = true

		print("==============================")
		print("TRASH GOAL COMPLETED!")
		print("FORCING DEPLOYMENT TIMER TO ZERO!")
		print("==============================")

		# FORCE FILTERBOT TIMER TO ZERO

		if is_instance_valid(active_deployed_bot):

			active_deployed_bot.lifetime_time_left = 0.0

			# STOP FILTERBOT AND REQUEST RETURN

			stop_filterbot_for_reeling()

			# KEEP THE ZERO TIMER VISIBLE

			deployed_timer_label.text = "TIME LEFT: 0.0"
			deployed_timer_label.show()


	collected_this_run = maxi(
		GameData.total_trash - run_start_total_trash,
		0
	)

	update_trash_counter()

	print(
		"TRASH COLLECTED: ",
		collected_this_run,
		"/",
		trash_goal
	)

	if collected_this_run >= trash_goal and not goal_reached:

		goal_reached = true

		print("==============================")
		print("TRASH GOAL COMPLETED!")
		print("WAITING FOR FILTERBOT TO RETURN")
		print("==============================")


# ==========================================
# CANNON FIRING
# ==========================================

func _on_cannon_fired(
	spawn_position: Vector2,
	launch_direction: Vector2
) -> void:

	if is_changing_scene:
		return

	if waiting_for_reel_in or is_reeling_in:
		return

	if is_instance_valid(active_launched_bot):
		return

	if is_instance_valid(active_deployed_bot):
		return

	print("Cannon fired!")

	var filterbot = FILTERBOT_LAUNCHED.instantiate()

	if not filterbot is CharacterBody2D:
		push_error("Launched FilterBot must be CharacterBody2D!")
		filterbot.free()
		return

	if not filterbot.has_method("launch"):
		push_error("Launched FilterBot is missing launch()!")
		filterbot.free()
		return

	if not filterbot.has_signal("reached_peak"):
		push_error("Launched FilterBot is missing reached_peak signal!")
		filterbot.free()
		return

	filterbot.reached_peak.connect(
		_on_filterbot_reached_peak
	)

	world.add_child(filterbot)

	filterbot.global_position = spawn_position

	active_launched_bot = filterbot

	camera.target = filterbot

	var cannon_power = GameData.get_cannon_power()

	filterbot.launch(
		launch_direction.normalized() * cannon_power
	)

	print("Cannon power: ", cannon_power)


# ==========================================
# DEPLOY FILTERBOT
# ==========================================

func _on_filterbot_reached_peak(
	peak_position: Vector2
) -> void:

	if is_changing_scene:
		return

	active_launched_bot = null

	var deployed_bot = FILTERBOT_DEPLOYED.instantiate()

	if not deployed_bot is CharacterBody2D:
		push_error("Deployed FilterBot must be CharacterBody2D!")
		deployed_bot.free()
		return

	if not deployed_bot.has_method("collect_trash"):
		push_error("FilterBot is missing collect_trash()!")
		deployed_bot.free()
		return

	if not deployed_bot.has_method("setup_spring_connection"):
		push_error("FilterBot is missing setup_spring_connection()!")
		deployed_bot.free()
		return

	if not deployed_bot.has_method("begin_reeling_to_cannon"):
		push_error("FilterBot is missing begin_reeling_to_cannon()!")
		deployed_bot.free()
		return

	deployed_bot.add_to_group("deployed_filterbot")

	deployed_bot.lifetime_expired.connect(
		_on_deployed_lifetime_expired
	)

	deployed_bot.trash_collected.connect(
		_on_trash_collected
	)

	deployed_bot.returned_to_cannon.connect(
		_on_deployed_returned_to_cannon
	)

	world.add_child(deployed_bot)

	deployed_bot.global_position = peak_position

	active_deployed_bot = deployed_bot

	deployed_bot.setup_spring_connection(
		cannon,
		world
	)

	deployed_timer_label.show()

	update_trash_counter()

	camera.target = deployed_bot

	print("FilterBot deployed and connected to Cannon!")


# ==========================================
# REEL ZONE
# ==========================================

func _on_reel_zone_body_entered(body: Node2D) -> void:

	if body != active_deployed_bot:
		return

	if not body.is_in_group("deployed_filterbot"):
		return

	print("FilterBot entered Reel Zone!")

	stop_filterbot_for_reeling()


# ==========================================
# STOP FILTERBOT
# ==========================================

func stop_filterbot_for_reeling() -> void:

	if waiting_for_reel_in or is_reeling_in:
		return

	if not is_instance_valid(active_deployed_bot):
		return

	active_deployed_bot.stop_for_reeling()

	waiting_for_reel_in = true

	deployed_timer_label.hide()

	if reel_prompt_label != null:

		reel_prompt_label.text = "PRESS R TO REEL IN"
		reel_prompt_label.show()

	print("FilterBot stopped!")
	print("Press R to return to Cannon.")


# ==========================================
# LIFETIME EXPIRED
# ==========================================

func _on_deployed_lifetime_expired() -> void:

	if waiting_for_reel_in or is_reeling_in:
		return

	print("FilterBot lifetime expired!")

	stop_filterbot_for_reeling()


# ==========================================
# R KEY INPUT
# ==========================================

func _unhandled_input(event: InputEvent) -> void:

	if not waiting_for_reel_in:
		return

	if is_reeling_in:
		return

	if event is InputEventKey:

		if event.pressed and not event.echo:

			if event.keycode == KEY_R or event.physical_keycode == KEY_R:

				get_viewport().set_input_as_handled()

				reel_in_filterbot()


# ==========================================
# START REELING
# ==========================================

func reel_in_filterbot() -> void:

	if not waiting_for_reel_in:
		return

	if is_reeling_in:
		return

	if not is_instance_valid(active_deployed_bot):
		return

	waiting_for_reel_in = false
	is_reeling_in = true

	if reel_prompt_label != null:
		reel_prompt_label.text = "RETURNING TO CANNON..."

	var started = active_deployed_bot.begin_reeling_to_cannon(
		cannon
	)

	if not started:

		push_error("Could not start FilterBot return!")

		is_reeling_in = false
		waiting_for_reel_in = true

		return

	print("FilterBot returning to Cannon!")


# ==========================================
# FILTERBOT REACHED CANNON
# ==========================================

func _on_deployed_returned_to_cannon() -> void:

	if is_changing_scene:
		return

	print("FilterBot reached Cannon!")

	active_deployed_bot = null

	waiting_for_reel_in = false
	is_reeling_in = false

	if reel_prompt_label != null:
		reel_prompt_label.hide()

	# CHECK THE COLLECTED TRASH GOAL.

	if goal_reached:

		print("VICTORY! Opening Great Job scene!")

		open_great_job()

	else:

		print("Trash goal not completed. Opening Upgrade Menu.")

		open_upgrade_menu()


# ==========================================
# OPEN GREAT JOB SCENE
# ==========================================

func open_great_job() -> void:

	if is_changing_scene:
		return

	save_run_score()

	is_changing_scene = true

	if not ResourceLoader.exists(GREAT_JOB_SCENE):

		push_error(
			"Great Job scene not found: " + GREAT_JOB_SCENE
		)

		is_changing_scene = false
		return

	var error = get_tree().change_scene_to_file(
		GREAT_JOB_SCENE
	)

	if error != OK:

		push_error(
			"Could not open Great Job scene! Error: " + str(error)
		)

		is_changing_scene = false


# ==========================================
# OPEN UPGRADE MENU
# ==========================================

func open_upgrade_menu() -> void:

	if is_changing_scene:
		return

	save_run_score()

	is_changing_scene = true

	if not ResourceLoader.exists(UPGRADE_MENU_SCENE):

		push_error("Upgrade Menu scene not found!")

		is_changing_scene = false
		return

	var error = get_tree().change_scene_to_file(
		UPGRADE_MENU_SCENE
	)

	if error != OK:

		push_error("Could not open Upgrade Menu!")

		is_changing_scene = false
