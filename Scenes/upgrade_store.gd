
extends Node2D

@onready var upgrade_menu: Control = $UpgradeMenu


func _ready() -> void:
	upgrade_menu.hide()


func open_store() -> void:
	upgrade_menu.show()


func close_store() -> void:
	upgrade_menu.hide()
