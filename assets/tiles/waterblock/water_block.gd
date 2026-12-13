extends Interactible
class_name Water

@export var bridgeScene: PackedScene = preload("res://scenes/Tiles/Bridge.tscn")

@onready var fishing_sfx: AudioStreamPlayer3D = $FishingSFX
@onready var build_bridge_sfx: AudioStreamPlayer3D = $BuildBridgeSFX

func place_bridge() -> void:
	var tileRoot = get_parent().get_parent().get_parent()
	var interactibleScene = tileRoot.get_parent()
	var item = bridgeScene.instantiate()
	interactibleScene.add_child(item)
	build_bridge_sfx.play()
	item.global_position = tileRoot.global_position
	queue_free()

func fish_4_fish() -> void:
	print("Fischi, Fischi, Fischi...")
	# fishing_sfx.play()
	pass
	
func damage_self(_damage_amount) -> void:
	pass
