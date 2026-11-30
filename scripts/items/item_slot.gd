class_name ItemSlot
extends PanelContainer

@onready var item_icon: TextureRect = $ItemIcon
@onready var selection_border: ReferenceRect = $SelectionBorder
@onready var item_count_label: Label = $ItemCountLabel

var slot_index: int = 0
var item: InventoryItemData = null
var item_count: int = 0
var is_selected: bool = false


func _ready() -> void:
	refresh_ui()


func is_empty() -> bool:
	return item == null or item_count <= 0


func can_stack(new_item: InventoryItemData) -> bool:
	return not is_empty() and item.name == new_item.name and item_count < item.stack_amount


func add_item(new_item: InventoryItemData) -> bool:
	if new_item.stack_amount <= 0:
		return false

	if is_empty():
		item = new_item
		item_count = 1
		refresh_ui()
		return true

	if can_stack(new_item):
		item_count += 1
		refresh_ui()
		return true

	return false


func remove_one() -> void:
	if is_empty():
		return

	item_count -= 1
	if item_count <= 0:
		clear()
	else:
		refresh_ui()


func clear() -> void:
	item = null
	item_count = 0
	refresh_ui()


func set_selected(selected: bool) -> void:
	is_selected = selected
	refresh_ui()


func refresh_ui() -> void:
	if not is_node_ready():
		return

	selection_border.visible = is_selected

	if is_empty():
		item_icon.texture = null
		item_count_label.text = ""
	else:
		item_icon.texture = item.inv_icon
		item_count_label.text = str(item_count) if item_count > 1 else ""


func _get_drag_data(_at_position: Vector2) -> Variant:
	if not Inventory.is_open or is_empty():
		return null

	var preview := TextureRect.new()
	preview.texture = item.inv_icon
	preview.custom_minimum_size = Vector2(40, 40)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	set_drag_preview(preview)

	item_icon.visible = false
	item_count_label.visible = false

	return self


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return Inventory.is_open and data is ItemSlot and data != self


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var source_slot: ItemSlot = data
	Inventory.swap_slots(source_slot, self)


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		item_icon.visible = true
		item_count_label.visible = true
