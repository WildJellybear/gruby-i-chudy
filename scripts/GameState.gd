class_name GameState
extends Resource

## Scene path of the level, e.g. "res://scenes/world.tscn"
@export var level_path: String = ""

## Optional ID of the checkpoint node that created this snapshot
@export var checkpoint_id: StringName = &""

## Which character is currently controlled: &"gruby" or &"chudy"
@export var active_character: StringName = &"gruby"

## Per-character snapshots
@export var gruby: CharacterState
@export var chudy: CharacterState

## Global progression (mirrors Flags autoload: flag.id -> value)
@export var flags: Dictionary[StringName, bool] = {}

## Shared inventory snapshot
@export var inventory_slots: Array[InventorySlotState] = []
@export var selected_hotbar_index: int = 0

## Optional escape hatch for per-level one-time world state
## e.g. { "res://scenes/world.tscn": { "opened_chests": [&"chest_1"] } }
@export var level_states: Dictionary = {}
