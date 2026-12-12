class_name Backpack extends Node3D

@onready var backpack_mesh = $backpack

func set_color(value: Color) -> void:
	print(str(backpack_mesh.get_instance_id(), " set color -> ", value))
	(backpack_mesh.material_override as ShaderMaterial).set_shader_parameter("tint", value)
