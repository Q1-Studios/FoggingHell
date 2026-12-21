class_name ActionItem
extends PickupItem


@export var breakable:Array[ItemEnums.ITEMS]
@export var damage:float = 5.0

func _ready() -> void:
	stackable = false 
#This function is not to be overritten by anyone!!
#This function is called on player Action
func action() -> void:
		itemAction()
		consume()
#This is the Action that the Item takes upon player Action
func itemAction()->void: 
	pass
#This is for Consumable Items 
func consume()->void: 
	pass
	
	
	
