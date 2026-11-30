class_name InventoryItemData
extends RefCounted

var name: String
var type: String
var inv_icon: Texture2D
var stack_amount: int
var item_path: String
var use_duration: float
var effect_value: int


func _init(source: Item) -> void:
	name = source.name
	type = source.type
	inv_icon = source.inv_icon
	stack_amount = source.stack_amount
	item_path = source.item_path
	use_duration = source.use_duration
	effect_value = source.effect_value
