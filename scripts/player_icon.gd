extends Sprite3D

@export var target:Node3D
@export var Offset:Vector3 = Vector3(0,1,0)



func _process(_delta: float) -> void:
	global_position = target.global_position+Offset
