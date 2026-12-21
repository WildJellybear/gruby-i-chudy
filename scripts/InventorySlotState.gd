class_name InventorySlotState
extends Resource

## Index of the slot in Inventory.slots (0..17).
@export var slot_index: int = 0

## Resource path to the Item .tres file stored in this slot.
@export var item_resource_path: String = ""

## Number of stacked items in this slot.
@export var count: int = 0
