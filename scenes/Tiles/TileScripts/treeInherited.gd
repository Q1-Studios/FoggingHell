extends "res://scenes/Tiles/TileScripts/interactible.gd"
class_name OurTree

@export var plankScene: PackedScene = preload("res://scenes/Items/Plank.tscn")

@onready var chop_sfx: AudioStreamPlayer3D = $ChopSFX

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
	
func damage_self(damage_amount) -> void:
	takeDamage(damage_amount, plankScene)
	chop_sfx.play()
