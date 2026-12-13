class_name Interactible
extends Node3D

var health: int = 100

@export var drop_height: float = 0.6

func takeDamage(damage_amount, itemScene) -> void:
	health = health - damage_amount
	print(health)
	if health == 0:
		var tileRoot = get_parent().get_parent().get_parent()
		var interactibleScene = tileRoot.get_parent()
		var item = itemScene.instantiate()
		interactibleScene.add_child(item)
		item.global_position = tileRoot.global_position + Vector3.UP * drop_height
		tileRoot.queue_free()

func spawnItem(itemScene) -> void:
	var tileRoot = get_parent().get_parent().get_parent()
	var interactibleScene = tileRoot.get_parent()
	var item = itemScene.instantiate()
	interactibleScene.add_child(item)
	item.global_position = tileRoot.global_position + Vector3.UP * drop_height
