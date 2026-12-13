extends Node3D

@export var bake_interval: float = 0.1
@export var childHolder: Node3D
@export var pollrate: float = 1.0
@export var material: Material
@export var factor: float = 10.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
var t: float = 5000000.0
func _process(delta: float) -> void:
	if t<pollrate:
		t+=delta
		return
	t = 0.0
	
	
	
	var voxels: Dictionary[Vector3, Variant] = {}
	for child in get_all_path_children():
		for point in get_all_points(child):
			voxels[round(point*factor)/factor] = null
			#print(Vector3i(point*1000))
	
	kill_all_children()
	for point in voxels.keys():
		var cube := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3.ONE / factor
		box.material = material
		cube.mesh = box
		cube.position = point
		
		childHolder.add_child(cube)

func kill_all_children():
	for child in childHolder.get_children():
		child.queue_free()

func get_all_points(p: Path3D) -> PackedVector3Array:
	p.curve.bake_interval = 1/factor
	return p.curve.get_baked_points()

func get_all_path_children():
	return find_children("*", "Path3D", true, false)
