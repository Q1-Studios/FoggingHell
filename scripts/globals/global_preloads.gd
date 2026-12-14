extends Node

# This class serves to prevent cyclic dependency errors when loading the project
# E.g. Within the Iron scene there was a script that depended on the Iron scene (that it itself was part of)

const AXE_ITEM: PackedScene = preload("res://scenes/Items/Axe.tscn")
const BERRY_ITEM: PackedScene = preload("res://scenes/Items/berry.tscn")
const BRIDGE_ITEM: PackedScene = preload("res://scenes/Items/Bridge.tscn")
const COAL_ITEM: PackedScene = preload("res://scenes/Items/Coal.tscn")
const COBBLE_ITEM: PackedScene = preload("res://scenes/Items/Cobble.tscn")
const FISH_ITEM: PackedScene = preload("res://scenes/Items/Fish.tscn")
const FISHING_POLE_ITEM: PackedScene = preload("res://scenes/Items/FishingPole.tscn")
const HAMMER_ITEM: PackedScene = preload("res://scenes/Items/Hammer.tscn")
const HASTE_ITEM: PackedScene = preload("res://scenes/Items/Haste.tscn")
const HEAL_ITEM: PackedScene = preload("res://scenes/Items/Heal.tscn")
const IRON_ITEM: PackedScene = preload("res://scenes/Items/Iron.tscn")
const PICKAXE_ITEM: PackedScene = preload("res://scenes/Items/Pickaxe.tscn")
const PLANK_ITEM: PackedScene = preload("res://scenes/Items/Plank.tscn")
const REVIVE_ITEM: PackedScene = preload("res://scenes/Items/Revive.tscn")
const TORCH_ITEM: PackedScene = preload("res://scenes/Items/Torch.tscn")
const WEAPON_IRON_ITEM: PackedScene = preload("res://scenes/Items/WeaponIron.tscn")
const WEAPON_WOOD_ITEM: PackedScene = preload("res://scenes/Items/WeaponWood.tscn")
const WEED_ITEM: PackedScene = preload("res://scenes/Items/Weed.tscn")

const PLAYER_HEAD: PackedScene = preload("res://scenes/head.tscn")
