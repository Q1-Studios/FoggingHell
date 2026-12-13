extends Node3D
class_name AudioRemnant

@export_group("Internal")
@export var mine_rock_sfx: AudioStreamPlayer3D
@export var chop_tree_sfx: AudioStreamPlayer3D
@export var harvest_plant_sfx: AudioStreamPlayer3D
@export var build_bridge_sfx: AudioStreamPlayer3D

enum SFX {
	NULL, MINE_ROCK, CHOP_TREE, HARVEST_PLANT, BUILD_BRIDGE, 
}

var to_play: SFX = SFX.NULL

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var player: AudioStreamPlayer3D = null
	
	match to_play:
		SFX.MINE_ROCK: player = mine_rock_sfx
		SFX.CHOP_TREE: player = chop_tree_sfx
		SFX.HARVEST_PLANT: player = harvest_plant_sfx
		SFX.BUILD_BRIDGE: player = build_bridge_sfx
		_:
			push_warning("An AudioRemnant was created without a valid sound")
			queue_free()
			return
	
	if not player == null:
		player.play()
		player.finished.connect(_on_audio_finished)
	
func _on_audio_finished() -> void:
	queue_free()
