
extends Node2D


# ==========================================
# SCENE REFERENCES
# ==========================================

const FILTERBOT_LAUNCHED = preload(
	"res://Scenes/filter_bot_launched.tscn"
)

const FILTERBOT_DEPLOYED = preload(
	"res://Scenes/filter_bot_deployed.tscn"
)


# ==========================================
# SETTINGS
# ==========================================

@export var launch_speed: float = 1000.0
@export var camera_travel_duration: float = 2.0


# ==========================================
# NODE REFERENCES
# ==========================================

@onready var world: Node2D = $World
@onready var cannon: Node2D = $World/Cannon
@onready var camera: Camera2D = $Camera2D

@onready var deployed_timer_label: Label = $HUD/DeployedTimerLabel
@onready var trash_counter_label: Label = $HUD/TrashCounterLabel

# UPGRADE STORE
@onready var upgrade_store: Node2D = $UpgradeStore


# ==========================================
# GAME VARIABLES
# ==========================================

var active_launched_bot: CharacterBody2D = null
var active_deployed_bot: CharacterBody2D = null

var is_changing_scene: bool = false


# ==========================================
# INITIALIZATION
# ==========================================

func _ready() -> void:

	print("Gameplay initialized!")

	deployed_timer_label.hide()

	trash_counter_label.text = "TRASH COLLECTED: %d" % GameData.total_trash

	# CHECK CANNON SIGNAL
	if not cannon.has_signal("fired"):

		push_error("Cannon.gd is missing its fired signal!")
		return

	# CONNECT CANNON
	cannon.fired.connect(_on_cannon_fired)

	# CONNECT UPGRADE MENU CONTINUE SIGNAL
	if upgrade_store.upgrade_menu.has_signal("continue_game"):

		upgrade_store.upgrade_menu.continue_game.connect(
			_on_upgrade_continue
		)

	else:

		push_error("UpgradeMenu is missing the continue_game signal!")

	# CAMERA STARTS AT CANNON
	camera.set("target", cannon)

	print("Gameplay ready!")


# ==========================================
# UPDATE TIMER DISPLAY
# ==========================================

func _process(_delta: float) -> void:

	if is_instance_valid(active_deployed_bot):

		var time_left = float(
			active_deployed_bot.get("lifetime_time_left")
		)

		deployed_timer_label.text = "TIME LEFT: %.1f" % time_left

		deployed_timer_label.show()


# ==========================================
# CANNON FIRING
# ==========================================

func _on_cannon_fired(
	spawn_position: Vector2,
	launch_direction: Vector2
) -> void:

	if is_instance_valid(active_launched_bot):
		return

	if is_instance_valid(active_deployed_bot):
		return

	if is_changing_scene:
		return

	var filterbot = FILTERBOT_LAUNCHED.instantiate()

	if not filterbot is CharacterBody2D:

		push_error("Launched FilterBot must be CharacterBody2D!")
		filterbot.free()
		return

	if not filterbot.has_method("launch"):

		push_error("FilterBotLaunched.gd is not attached correctly!")
		filterbot.free()
		return

	if not filterbot.has_signal("reached_peak"):

		push_error("Missing reached_peak signal!")
		filterbot.free()
		return

	# ADD FILTERBOT TO WORLD
	world.add_child(filterbot)

	filterbot.global_position = spawn_position

	# CONNECT PEAK SIGNAL
	filterbot.reached_peak.connect(
		_on_filterbot_reached_peak
	)

	active_launched_bot = filterbot

	# CAMERA FOLLOWS LAUNCHED FILTERBOT
	camera.set("target", filterbot)

	# LAUNCH FILTERBOT
	filterbot.launch(
		launch_direction.normalized() * launch_speed
	)

	print("FilterBot spawned successfully!")


# ==========================================
# FILTERBOT DEPLOYMENT
# ==========================================

func _on_filterbot_reached_peak(
	peak_position: Vector2
) -> void:

	print("FilterBot reached peak height!")

	active_launched_bot = null

	var deployed_bot = FILTERBOT_DEPLOYED.instantiate()

	if not deployed_bot is CharacterBody2D:

		push_error("Deployed FilterBot must be CharacterBody2D!")
		deployed_bot.free()
		return

	if not deployed_bot.has_signal("lifetime_expired"):

		push_error("Missing lifetime_expired signal!")
		deployed_bot.free()
		return

	if not deployed_bot.has_signal("trash_collected"):

		push_error("Missing trash_collected signal!")
		deployed_bot.free()
		return

	# ADD DEPLOYED FILTERBOT
	world.add_child(deployed_bot)

	deployed_bot.global_position = peak_position

	# CONNECT SIGNALS
	deployed_bot.lifetime_expired.connect(
		_on_deployed_lifetime_expired
	)

	deployed_bot.trash_collected.connect(
		_on_trash_collected
	)

	active_deployed_bot = deployed_bot

	# UPDATE TRASH COUNTER
	trash_counter_label.text = "TRASH COLLECTED: %d" % GameData.total_trash

	# UPDATE TIMER
	deployed_timer_label.text = "TIME LEFT: %.1f" % float(
		deployed_bot.get("lifetime_time_left")
	)

	deployed_timer_label.show()

	# CAMERA FOLLOWS DEPLOYED FILTERBOT
	camera.set("target", deployed_bot)

	print("FilterBot deployed successfully!")


# ==========================================
# TRASH COLLECTION
# ==========================================

func _on_trash_collected(total: int) -> void:

	trash_counter_label.text = "TRASH COLLECTED: %d" % total

	print("Permanent trash counter updated: ", total)


# ==========================================
# FILTERBOT LIFETIME EXPIRED
# ==========================================

func _on_deployed_lifetime_expired() -> void:

	if is_changing_scene:
		return

	is_changing_scene = true

	print("================================")
	print("FilterBot lifetime expired!")
	print("Camera traveling to Upgrade Store...")
	print("================================")

	# UPDATE TIMER LABEL
	deployed_timer_label.text = "TIME UP!"

	# REMOVE DEPLOYED FILTERBOT
	if is_instance_valid(active_deployed_bot):

		active_deployed_bot.queue_free()

	active_deployed_bot = null
	active_launched_bot = null

	# CAMERA TRAVELS TO UPGRADE STORE
	camera.set("target", upgrade_store)

	# WAIT FOR CAMERA TRAVEL
	await get_tree().create_timer(
		camera_travel_duration
	).timeout

	# OPEN UPGRADE STORE
	if is_instance_valid(upgrade_store):

		upgrade_store.open_store()

		print("Upgrade Store opened!")

	else:

		push_error("UpgradeStore node is missing!")

	print("Upgrade Store transition completed!")


# ==========================================
# CONTINUE BUTTON
# ==========================================

func _on_upgrade_continue() -> void:

	print("Returning to Cannon...")

	# CLOSE UPGRADE MENU
	upgrade_store.close_store()

	# REFRESH PERMANENT TRASH COUNTER
	trash_counter_label.text = "TRASH COLLECTED: %d" % GameData.total_trash

	# CAMERA RETURNS TO CANNON
	camera.set("target", cannon)

	# HIDE OLD TIMER
	deployed_timer_label.hide()

	# ALLOW PLAYER TO START ANOTHER RUN
	is_changing_scene = false

	print("Ready for another run!")
