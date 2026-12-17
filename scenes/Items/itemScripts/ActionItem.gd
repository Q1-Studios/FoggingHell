@abstract
class_name ActionItem
extends PickupItem

#This function is not to be overritten by anyone!!
#This function is called on player Action
func action() -> void:
		itemAction()
		consume()

#This is the Action that the Item takes upon player Action
@abstract func itemAction()->void 
#This is for Consumable Items 
@abstract func consume()->void 
