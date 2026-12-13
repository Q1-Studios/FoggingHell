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
	for entry: Vector2 in mission:
		if entry[1] > 0:
			remaining[int(entry[0])] = int(remaining.get(int(entry[0]), 0) + entry.y)
	is_goal = true
	started = false
	completed = false
	set_stage(STAGE_BROKEN)
	mission_label.text = _get_mission_text(remaining)

func set_stage(stage: int) -> void:
	for i in cabins.size():
		var active = (i == stage)
		cabins[i].visible = active
		cabinColliders[i].set("disabled", not active)


func repair(player: Player) -> void:
	if completed or not is_goal:
		return

	var inv: Array = player.inventory_array
	var handed_in: Dictionary = {}
	for i in range(inv.size() - 1, -1, -1):
		var stack: Vector2 = inv[i]
		var item = int(stack.x)
		var needed: int = remaining.get(item, 0)
		if needed <= 0:
			continue
		var take = mini(int(stack.y), needed)
		if take <= 0:
			continue
		remaining[item] = needed - take
		handed_in[item] = handed_in.get(item, 0) + take
		stack.y -= take
		if stack.y <= 0:
			inv.remove_at(i)
		else:
			inv[i] = stack

	if handed_in.is_empty():
		return

	if not _hasItem(inv, player.active_hand):
		player.active_hand = InventoryEnums.ITEMS.EMPTY

	print("Hut: handed in ", handed_in, ". missing ", remaining)
	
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


func _hasItem(inv: Array, item: int) -> bool:
	for stack: Vector2 in inv:
		if int(stack[0]) == item and stack[1] > 0:
			return true
	return false
