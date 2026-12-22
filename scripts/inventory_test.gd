extends Node3D
## Inventory test scene: open scenes/inventory_test.tscn and press F6.
##
## Tiles spawn already destroyed, so you can pick them up before harvesting works.
## Values the tile scenes don't set yet are filled in here, only while unset.
## The panel on screen lists what was filled in, so you know what is still missing.

const INVENTORY_SCENE: PackedScene = preload("res://scenes/Inventory.tscn")
const COAL: PackedScene = preload("res://scenes/Tiles/Coal.tscn")
const TREE: PackedScene = preload("res://scenes/Tiles/Tree.tscn")
const BERRY: PackedScene = preload("res://scenes/Tiles/BerryBush.tscn")
const ROCK: PackedScene = preload("res://scenes/Tiles/Rock.tscn")
const IRON: PackedScene = preload("res://scenes/Tiles/Iron.tscn")
const HEAL: PackedScene = preload("res://scenes/Tiles/HealPlant.tscn")
const PICKAXE: PackedScene = preload("res://assets/models/items/pickaxe.tscn")

const LOG_ICON: Texture2D = preload("res://assets/textures/CraftingUI/log.png")
const TORCH_ICON: Texture2D = preload("res://assets/textures/CraftingUI/torch.png")

const TEST_MAX_STACK: int = 3
const CAMERA_OFFSET: Vector3 = Vector3(-8.4, 10.0, 0.0)

var inv: Inventory
var _filled: Dictionary = {} # what was missing -> where
var _skipped: PackedStringArray = []
var _last_action: String = ""

@onready var player: Player = $Player
@onready var camera: Camera3D = $Camera
@onready var state_label: Label = $UI/Panel/State


func _ready() -> void:
	inv = INVENTORY_SCENE.instantiate()
	$UI.add_child(inv)
	inv.position = Vector2(10, 10)
	player.inv = inv.assignPlayer(player)

	if inv.get("maxInvenotryStackCount") == 0:
		inv.set("maxInvenotryStackCount", TEST_MAX_STACK)
		_note("max stack", "set to %d" % TEST_MAX_STACK)

	camera.rotation_degrees = Vector3(-50, -90, 0)
	camera.position = player.position + CAMERA_OFFSET

	# x is "up" on screen, z is "right". Items are far enough apart
	# that only one is inside the player's ItemArea at a time.
	# Four coal: fills a stack of 3 and starts a second one.
	for z in [-5.25, -1.75, 1.75, 5.25]:
		_spawn("Coal", COAL, ItemEnums.ITEMS.COAL, Vector3(3.5, 0, z))
	for z in [-5.25, -1.75]:
		_spawn("Wood", TREE, ItemEnums.ITEMS.WOOD, Vector3(7.0, 0, z), LOG_ICON)
	for z in [1.75, 5.25]:
		_spawn("Berry", BERRY, ItemEnums.ITEMS.BERRY, Vector3(7.0, 0, z))

	_spawn("Stone", ROCK, ItemEnums.ITEMS.STONE, Vector3(10.5, 0, -5.25))
	_spawn("Iron", IRON, ItemEnums.ITEMS.IRON, Vector3(10.5, 0, -1.75))
	_spawn("Weed", HEAL, ItemEnums.ITEMS.WEED, Vector3(10.5, 0, 1.75))

	var torch := _spawn("Torch (not stackable)", COAL, ItemEnums.ITEMS.TORCH, Vector3(10.5, 0, 5.25))
	if torch:
		torch.type = ItemEnums.ITEMS.TORCH
		torch.texture = TORCH_ICON
		torch.stackable = false

	_spawn_pickaxe(Vector3(0, 0, 4.5))

	# Still standing, behind the start position: E must do nothing here.
	_spawn("Unbroken coal", COAL, ItemEnums.ITEMS.COAL, Vector3(-4.0, 0, 0), null, false)


# The pickaxe is a tool, not a tile, so there is nothing to break first.
func _spawn_pickaxe(pos: Vector3) -> void:
	var pickaxe: PickupItem = PICKAXE.instantiate()
	$Items.add_child(pickaxe)
	# The model is about 3.4 units tall: shrink it, stand it on the floor, face the camera.
	pickaxe.scale = Vector3.ONE * 0.25
	pickaxe.rotation_degrees = Vector3(0, 90, 0)
	pickaxe.position = pos + Vector3.UP * 0.2
	_add_label(pickaxe, "Pickaxe", 1.2)


func _add_label(target: Node3D, text: String, height: float) -> void:
	var label := Label3D.new()
	label.text = text
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.pixel_size = 0.008
	# Undo the target's own scale so every label has the same size and height.
	label.position = Vector3(0, height / target.scale.x, 0)
	label.scale = Vector3.ONE / target.scale.x
	target.add_child(label)


func _spawn(title: String, scene: PackedScene, type: ItemEnums.ITEMS, pos: Vector3,
		icon: Texture2D = null, broken: bool = true) -> DestroyableItem:
	var tile: DestroyableItem = scene.instantiate()
	var tile_name := scene.resource_path.get_file()

	if tile.item.find_child("ItemCollider") == null:
		if not _skipped.has(tile_name):
			_skipped.append(tile_name)
		tile.free()
		return null

	if tile.type == ItemEnums.ITEMS.EMPTY:
		tile.type = type
		_note("type", tile_name)
	if tile.texture == null and icon != null:
		tile.texture = icon
		_note("texture", tile_name)
	if "mesh" in tile and tile.get("mesh") == null:
		tile.set("mesh", tile.item.find_children("*", "MeshInstance3D")[0])
		_note("mesh", tile_name)

	$Items.add_child(tile)
	tile.position = pos + Vector3.UP * 0.1
	if broken:
		tile.destroyTile()

	_add_label(tile, title, 1.2 if broken else 2.0)
	return tile


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return

	match key.physical_keycode:
		KEY_R:
			get_tree().reload_current_scene()
		KEY_X:
			var removed := inv.removeFromInventoryAtPos(inv.currentSelectedInvSlot)
			_last_action = "X: removed %s" % _name_of(removed)
		KEY_F:
			var equipped := inv.currentlyEquipped()
			if equipped == null:
				_last_action = "F: nothing equipped"
			else:
				inv.removeItem(equipped)
				_last_action = "F: removeItem(%s)" % _name_of(equipped)
		KEY_T:
			var recipe: Dictionary[ItemEnums.ITEMS, int] = {
				ItemEnums.ITEMS.WOOD: 1,
				ItemEnums.ITEMS.COAL: 1,
			}
			var had_all := inv.containsItemList(recipe)
			var taken := PackedStringArray(inv.RemoveListOfItems(recipe).map(_name_of))
			_last_action = "T: containsItemList = %s, took: %s" % [had_all, ", ".join(taken)]


func _process(_delta: float) -> void:
	camera.position = player.position + CAMERA_OFFSET

	var lines := PackedStringArray([
		"WASD move    E pick up    , next slot    . previous slot",
		"X remove 1 from selected slot    F removeItem(equipped)",
		"T take torch recipe (1 wood + 1 coal)    R reset",
		"",
	])
	for i in inv.inventoryUISlots.size():
		var marker := ">" if i == inv.currentSelectedInvSlot else "  "
		lines.append("%s slot %d: %s" % [marker, i + 1, _describe(i)])
	if inv.inventorySlots.size() > inv.inventoryUISlots.size():
		lines.append("!! %d slots of data, only %d on screen" % [inv.inventorySlots.size(), inv.inventoryUISlots.size()])
	lines.append("equipped: %s    full: %s" % [_name_of(inv.currentlyEquipped()), inv.isInventoryFull()])
	lines.append(_last_action)

	if not _filled.is_empty():
		lines.append("Filled in by this test (still missing in your project):")
		for what in _filled:
			lines.append("  %s: %s" % [what, ", ".join(_filled[what])])
	if not _skipped.is_empty():
		lines.append("Not spawned, item has no ItemCollider: %s" % ", ".join(_skipped))

	state_label.text = "\n".join(lines)


func _describe(i: int) -> String:
	var slots := inv.inventorySlots
	if i >= slots.size() or slots[i] == null or slots[i].stack.is_empty():
		return "empty"
	var first: Variant = slots[i].stack[0]
	var what := _name_of(first) if is_instance_valid(first) else "NULL (pickup failed)"
	return "%s x%d" % [what, slots[i].stack.size()]


func _name_of(item: Variant) -> String:
	if not is_instance_valid(item):
		return "nothing"
	return ItemEnums.ITEMS.find_key(item.type)


func _note(what: String, where: String) -> void:
	if not _filled.has(what):
		_filled[what] = PackedStringArray()
	if not _filled[what].has(where):
		var list: PackedStringArray = _filled[what]
		list.append(where)
		_filled[what] = list
