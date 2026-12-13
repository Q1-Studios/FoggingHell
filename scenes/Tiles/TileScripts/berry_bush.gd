extends "res://scenes/Tiles/TileScripts/interactible.gd"
class_name BerryBush

@export var berryScene: PackedScene = preload("res://scenes/Items/berry.tscn")

@onready var harvest_sfx: AudioStreamPlayer3D = $HarvestSFX

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func damage_self(damage_amount) -> void:
	takeDamage(damage_amount, berryScene)
	harvest_sfx.play()
