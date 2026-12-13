extends Node

@export var audio_remnant_scene: PackedScene

func play_audio(audio: AudioRemnant.SFX, pos: Vector3) -> void:
	var remnant: AudioRemnant = audio_remnant_scene.instantiate()
	remnant.to_play = audio
	remnant.position = pos
	get_tree().root.add_child(remnant)
