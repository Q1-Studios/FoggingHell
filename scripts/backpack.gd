class_name Backpack extends Node3D

@onready var backpack_mesh = $backpack
@onready var playerIcon = $"../PlayerIcon"

func set_color(value: Color) -> void:
	(backpack_mesh.material_override as ShaderMaterial).set_shader_parameter("tint", value)
	playerIcon.modulate = value; 
	
