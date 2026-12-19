extends Node

const ITEM_SLOT_SCENE := preload("res://scenes/items/item_slot.tscn")
const HOTBAR_SIZE: int = 6
const BACKPACK_ROWS: int = 2
const TOTAL_SLOTS: int = HOTBAR_SIZE * (1 + BACKPACK_ROWS) # 18 slotów (3 rzędy po 6)
const CONSUMABLE_TYPES: Array[String] = ["Food", "Mixture"]
const DROP_DISTANCE: float = 18.0

var slots: Array[ItemSlot] = []
var selected_slot_index: int = 0
var is_open: bool = false

var hotbar_grid: GridContainer = null
var backpack_grid: GridContainer = null
var use_progress_bar: ProgressBar = null

var _hold_timer: float = 0.0
var _hold_consumed: bool = false


func _ready() -> void:
	for i in range(TOTAL_SLOTS):
		var slot: ItemSlot = ITEM_SLOT_SCENE.instantiate()
		slot.slot_index = i
		add_child(slot)
		slots.append(slot)
	Events.player_changed.connect(func(_p): _reset_hold_ui())


func attach_to_ui(
	p_hotbar_grid: GridContainer,
	p_backpack_grid: GridContainer,
	p_progress_bar: ProgressBar
) -> void:
	hotbar_grid = p_hotbar_grid
	backpack_grid = p_backpack_grid
	use_progress_bar = p_progress_bar

	for i in range(slots.size()):
		var slot := slots[i]
		if slot.get_parent():
			slot.get_parent().remove_child(slot)

		if i < HOTBAR_SIZE:
			hotbar_grid.add_child(slot)
		else:
			backpack_grid.add_child(slot)

	backpack_grid.visible = is_open
	_reset_hold_ui()
	select_hotbar_slot(selected_slot_index)


func _get_active_player() -> Player:
	if Game.player != null:
		return Game.player
	var fallback := get_tree().get_first_node_in_group("playable_characters")
	if fallback is Player:
		return fallback
	return null


func prep_item(new_item: Node) -> InventoryItemData:
	var data := InventoryItemData.new(new_item.item_res)
	if data.item_path.is_empty():
		data.item_path = new_item.scene_file_path
	return data


func add_item(item: InventoryItemData) -> bool:
	# 1. Najpierw spróbuj dołożyć do istniejącego stacka tego samego przedmiotu
	for slot in slots:
		if slot.can_stack(item):
			slot.add_item(item)
			Events.item_picked_up.emit(item)
			return true

	# 2. Jeśli nie ma wolnego stacka, włóż w pierwszy pusty slot
	for slot in slots:
		if slot.is_empty():
			slot.add_item(item)
			Events.item_picked_up.emit(item)
			return true

	return false
	
	
func add_item_from_resource(item_res: Item, amount: int = 1) -> int:
	if item_res == null or amount <= 0:
		return 0

	var added: int = 0
	for _i in range(amount):
		var data := InventoryItemData.new(item_res)
		if add_item(data):
			added += 1
		else:
			break
	return added


func swap_slots(from_slot: ItemSlot, to_slot: ItemSlot) -> void:
	if from_slot == to_slot or from_slot.is_empty():
		return

	# Jeśli oba sloty mają ten sam przedmiot i w docelowym jest miejsce — połącz stacki
	if (
		not to_slot.is_empty()
		and to_slot.item.name == from_slot.item.name
		and to_slot.item_count < to_slot.item.stack_amount
	):
		var space_left := to_slot.item.stack_amount - to_slot.item_count
		var to_move := mini(space_left, from_slot.item_count)
		to_slot.item_count += to_move
		from_slot.item_count -= to_move
		if from_slot.item_count <= 0:
			from_slot.clear()
		else:
			from_slot.refresh_ui()
		to_slot.refresh_ui()
		return

	# W przeciwnym razie (pusty slot, inny item lub pełny stack) — zamień miejscami
	var temp_item := to_slot.item
	var temp_count := to_slot.item_count

	to_slot.item = from_slot.item
	to_slot.item_count = from_slot.item_count
	from_slot.item = temp_item
	from_slot.item_count = temp_count

	from_slot.refresh_ui()
	to_slot.refresh_ui()


func toggle() -> void:
	is_open = not is_open
	if backpack_grid:
		backpack_grid.visible = is_open
	if is_open:
		_reset_hold_ui()
	Events.inventory_toggled.emit(is_open)


func select_hotbar_slot(index: int) -> void:
	selected_slot_index = clampi(index, 0, HOTBAR_SIZE - 1)
	_reset_hold_ui()
	for i in range(HOTBAR_SIZE):
		slots[i].set_selected(i == selected_slot_index)


func get_selected_slot() -> ItemSlot:
	if slots.is_empty():
		return null
	return slots[selected_slot_index]

func _can_use_selected_slot() -> bool:
	var slot := get_selected_slot()
	if slot == null or slot.is_empty():
		return false
	var active_player := _get_active_player()
	return active_player != null and active_player.can_use_item(slot.item)

func use_selected_item() -> void:
	if not _can_use_selected_slot():
		return
		
	var slot := get_selected_slot()
	if slot == null or slot.is_empty():
		return

	var active_player := _get_active_player()
	var used_item := slot.item

	Events.item_used.emit(used_item, active_player)

	if used_item.type in CONSUMABLE_TYPES:
		slot.remove_one()


func drop_selected_item() -> void:
	var slot := get_selected_slot()
	if slot == null or slot.is_empty():
		return

	var dropped_item := slot.item
	if dropped_item.item_path.is_empty():
		push_warning("Brak ustawionej ścieżki item_path dla: " + dropped_item.name)
		return

	var active_player := _get_active_player()
	if active_player == null:
		return

	var item_scene := load(dropped_item.item_path) as PackedScene
	if item_scene == null:
		push_warning("Nie udało się załadować sceny: " + dropped_item.item_path)
		return

	var instance := item_scene.instantiate() as Node2D
	var drop_dir := active_player.facing_direction.normalized()
	if drop_dir == Vector2.ZERO:
		drop_dir = Vector2.DOWN

	active_player.get_parent().add_child(instance, true)
	instance.global_position = active_player.global_position + drop_dir * DROP_DISTANCE

	slot.remove_one()
	_reset_hold_ui()
	Events.item_dropped.emit(dropped_item)


func _reset_hold_ui() -> void:
	_hold_timer = 0.0
	if use_progress_bar:
		use_progress_bar.value = 0.0
		use_progress_bar.visible = false


func _process(delta: float) -> void:
	if is_open or not Input.is_action_pressed("use_item_hold"):
		_hold_consumed = false
		_reset_hold_ui()
		return

	if _hold_consumed:
		return

	if not _can_use_selected_slot():
		_reset_hold_ui()
		return
	var slot := get_selected_slot()
	if slot == null or slot.is_empty():
		_reset_hold_ui()
		return

	var duration := maxf(slot.item.use_duration, 0.1)
	_hold_timer += delta

	if use_progress_bar:
		use_progress_bar.max_value = duration
		use_progress_bar.value = _hold_timer
		use_progress_bar.visible = true

	if _hold_timer >= duration:
		use_selected_item()
		_hold_consumed = true
		_reset_hold_ui()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		toggle()
		get_viewport().set_input_as_handled()
		return

	for i in range(HOTBAR_SIZE):
		if event.is_action_pressed("hotbar_" + str(i + 1)):
			select_hotbar_slot(i)
			get_viewport().set_input_as_handled()
			return

	if event.is_action_pressed("drop_item"):
		drop_selected_item()
		get_viewport().set_input_as_handled()
		return

	if not is_open and event.is_action_pressed("use_item_instant"):
		use_selected_item()
		get_viewport().set_input_as_handled()
		return
		
