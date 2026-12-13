extends Control
@export var PlayerColor:Color
@onready var HealthOF =$Health1/Empty
@onready var HealthOE =$Health1/HeartFull 

@onready var HealthTF =$Health2/Empty
@onready var HealthTE = $Health2/Full 

@onready var HealthTHF = $Health3/Empty
@onready var HealthTHE =$Health3/Full 

var currentHealth:int=3
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func setColor(color:Color) -> void:
	PlayerColor = color
	HealthOF.modulate = color 
	HealthTF.modulate = color 
	HealthTHF.modulate = color 

func RemoveHealth() -> void: 
	if currentHealth ==3:
		HealthTHF.visible=false
	elif currentHealth ==2:
		HealthTF.visible=false
	elif currentHealth ==1:
		HealthOF.visible=false
	currentHealth-=1
func AddHealth() -> void: 
	if currentHealth ==2:
		HealthTHF.visible=true
	elif currentHealth ==1:
		HealthTF.visible=true
	elif currentHealth ==0:
		HealthOF.visible=true
	currentHealth+=1
		
func ResetHealh() -> void: 
	HealthTHF.visible=true
	HealthTF.visible=true
	HealthOF.visible=true
	currentHealth=3
		
