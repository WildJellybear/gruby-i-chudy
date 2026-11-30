extends Node2D

@export var item_res: Item

@onready var sprite: Sprite2D = $Sprite2D

var players_in_range: Array[Player] = []


func _ready() -> void:
	if item_res != null and sprite.texture == null:
		sprite.texture = item_res.inv_icon


func _get_active_player() -> Player:
	if Game.player != null:
		return Game.player
	var fallback := get_tree().get_first_node_in_group("playable_characters")
	if fallback is Player:
		return fallback
	return null


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player and not players_in_range.has(body):
		players_in_range.append(body)


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body is Player:
		players_in_range.erase(body)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pick_up_item"):
		return

	var active_player := _get_active_player()
	if active_player == null or not players_in_range.has(active_player):
		return

	if Inventory.add_item(Inventory.prep_item(self)):
		get_viewport().set_input_as_handled()
		queue_free()
