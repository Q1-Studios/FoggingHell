extends "res://scenes/Tiles/TileScripts/interactible.gd"
class_name OurTree

@export var plankScene: PackedScene = preload("res://scenes/Items/Plank.tscn")


func damage_self(damage_amount) -> void:
	takeDamage(damage_amount, plankScene)
	AudioRemnantSpawner.play_audio(AudioRemnant.SFX.CHOP_TREE, position)
