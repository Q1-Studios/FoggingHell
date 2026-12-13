extends "res://scenes/Tiles/TileScripts/interactible.gd"
class_name Rock

@export var rockScene: PackedScene = preload("res://scenes/Items/Cobble.tscn")

@onready var chop_sfx: AudioStreamPlayer3D = $ChopSFX

func damage_self(damage_amount) -> void:
	takeDamage(damage_amount, rockScene)
	chop_sfx.play()
