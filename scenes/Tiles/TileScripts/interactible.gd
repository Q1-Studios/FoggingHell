class_name Interactible
extends Node3D

var health: int = 100
@onready var interactibleScene = get_parent().get_parent().get_parent().get_parent()

func takeDamage(damage_amount, itemScene) -> void:
	health = health - damage_amount
	print(health)
	if health == 0:		
		var item = itemScene.instantiate()
		interactibleScene.add_child(item)
		item.global_position = global_position
		get_parent().get_parent().get_parent().queue_free()
