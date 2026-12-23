extends Node2D

@export var item_res: Item
@export var grown_texture: Texture2D
@export var harvested_texture: Texture2D
@export_range(1, 16) var min_yield: int = 1
@export_range(1, 16) var max_yield: int = 3
@export var regrow_time: float = 15.0 # 0.0 -> krzak ma nie odrastać

@onready var sprite: Sprite2D = $Sprite2D
@onready var regrow_timer: Timer = $RegrowTimer

var is_harvested: bool = false
var interaction: InteractionComponent


func _ready() -> void:
	_update_visuals()

	interaction = InteractionComponent.new()

	interaction.configure(
		&"harvest_plant",
		"Harvest",
		_harvest,
		_can_harvest
	)

	add_child(interaction)



#func _get_active_player() -> Player:
	#if Game.player != null:
		#return Game.player
	#var fallback := get_tree().get_first_node_in_group("playable_characters")
	#if fallback is Player:
		#return fallback
	#return null
#
#
#func _is_active_player_in_range() -> bool:
	#var active_player := _get_active_player()
	#return active_player != null and players_in_range.has(active_player)
#
#
#func _on_player_changed(_new_player: Player) -> void:
	#pass


func _on_interact_area_body_entered(body: Node2D) -> void:
	interaction.player_entered(body)


func _on_interact_area_body_exited(body: Node2D) -> void:
	interaction.player_exited(body)


#func _unhandled_input(event: InputEvent) -> void:
	#if is_harvested or item_res == null:
		#return
	#if not event.is_action_pressed("harvest_plant"):
		#return
	#if not _is_active_player_in_range():
		#return
#
	#get_viewport().set_input_as_handled()
#
	#var amount := randi_range(min_yield, maxi(min_yield, max_yield))
	#var added := Inventory.add_item_from_resource(item_res, amount)
	#var overflow := amount - added
#
	#for _i in range(overflow):
		#_spawn_overflow_item()
#
	#is_harvested = true
	#_update_visuals()
#
#
	#if regrow_time > 0.0:
		#regrow_timer.start(regrow_time)
		

## Checks whether the plant can be harvested.
func _can_harvest(_player: Player) -> bool:
	return not is_harvested and item_res != null


## Harvests the plant and drops excess items.
func _harvest(_player: Player) -> void:
	var amount := randi_range(
		min_yield,
		maxi(min_yield, max_yield)
	)

	var added := Inventory.add_item_from_resource(
		item_res,
		amount
	)

	var overflow := amount - added

	for _i in range(overflow):
		_spawn_overflow_item()

	is_harvested = true
	_update_visuals()

	if regrow_time > 0.0:
		regrow_timer.start(regrow_time)


func _spawn_overflow_item() -> void:
	if item_res.item_path.is_empty():
		push_warning("Brak ustawionej ścieżki item_path dla: " + item_res.name)
		return

	var item_scene := load(item_res.item_path) as PackedScene
	if item_scene == null:
		push_warning("Nie udało się załadować sceny: " + item_res.item_path)
		return

	var drop := item_scene.instantiate() as Node2D
	get_parent().add_child(drop)
	# Lekki losowy rozrzut przed krzakiem, żeby upuszczone sztuki się na siebie nie nakładały
	var offset := Vector2(randf_range(-14.0, 14.0), randf_range(6.0, 16.0))
	drop.global_position = global_position + offset


func _on_regrow_timer_timeout() -> void:
	is_harvested = false
	_update_visuals()



func _update_visuals() -> void:
	if is_harvested:
		sprite.texture = harvested_texture
	else:
		sprite.texture = grown_texture
