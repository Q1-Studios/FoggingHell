extends "res://scripts/interactible.gd"
class_name Rock

@export var rockScene: PackedScene = preload("res://scenes/Items/Cobble.tscn")

func damage_self(damage_amount) -> void:
	takeDamage(damage_amount, rockScene)
