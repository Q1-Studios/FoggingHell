class_name GoalHut
extends Node3D

signal repair_completed(hut: GoalHut)

const STAGE_BROKEN = 0
const STAGE_REPAIRING = 1
const STAGE_DONE = 2

var remaining: Dictionary = {}
var is_goal = false
var started = false
var completed = false

@onready var cabins: Array[Node3D] = [$Cabin1, $Cabin2, $Cabin3]

@onready var cabinColliders: Array[CollisionShape3D] = [
	$Cabin1.find_children("*", "CollisionShape3D", true, false)[0],
	$Cabin2.find_children("*", "CollisionShape3D", true, false)[0],
	$Cabin3.find_children("*", "CollisionShape3D", true, false)[0]
]

@onready var mission_label: Label3D = $MissionLabel

@onready var success_jingle: AudioStreamPlayer = $SuccessJingle

func _ready() -> void:
	for i in cabins.size():
		if cabinColliders[i]:
			cabinColliders[i].disabled = not cabins[i].visible


func set_mission(mission: Array) -> void:
	remaining.clear()
	var items:Array = ItemEnums.ITEMS.keys()
	items.shuffle()
	for i in range(1,randi_range(2,5)):
		remaining[items[i]]=randi_range(1,8)
		items.remove_at(i)
	remaining.size()

func set_stage(stage: int) -> void:
	for i in cabins.size():
		var active = (i == stage)
		cabins[i].visible = active
		cabinColliders[i].set("disabled", not active)


func repair(player: Player) -> void:
	if completed or not is_goal:
		return
	for el in remaining: 
		if player.inv.containsItem(player.inv.currentlyEquipped()):
			player.inv.removeItemType(remaining.get(el))
		remaining.erase(el)
	mission_label.text = _get_mission_text(remaining)

	if not started:
		started = true
		set_stage(STAGE_REPAIRING)

	if _isDone():
		completed = true
		set_stage(STAGE_DONE)
		print("Hut repaired!")
		success_jingle.play()
		repair_completed.emit(self)

func _get_mission_text(mission: Dictionary) -> String:
	var lines := PackedStringArray()
	for item_type in mission:
		var item_name = InventoryEnums.ITEMS.find_key(item_type)
		if item_name == null:
			item_name = "UNKNOWN"
		var value: int = mission[item_type]
		if value <= 0:
			continue
		lines.append("%d x %s" % [value, item_name])
		
	return "\n".join(lines)

func _isDone() -> bool:
	for count in remaining.values():
		if count > 0:
			return false
	return true
