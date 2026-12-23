extends Node2D
## Collectible item that delegates input and hint selection to InteractionComponent.

@export var item_res: Item

## Local anchor offset for the hint; configurable per scene instance.
@export var hint_offset: Vector2 = Vector2(0, -8)

@onready var sprite: Sprite2D = $Sprite2D

var interaction: InteractionComponent


func _ready() -> void:
	if item_res != null and sprite.texture == null:
		sprite.texture = item_res.inv_icon

	interaction = InteractionComponent.new()

	interaction.configure(
		&"pick_up_item",
		"Pick up",
		_pick_up,
		_can_pick_up
	)

	interaction.hint_offset = hint_offset
	add_child(interaction)


func _on_area_2d_body_entered(body: Node2D) -> void:
	interaction.player_entered(body)


func _on_area_2d_body_exited(body: Node2D) -> void:
	interaction.player_exited(body)


## Checks whether the item can be picked up.
func _can_pick_up(_player: Player) -> bool:
	return (
		item_res != null
		and not is_queued_for_deletion()
	)


## Adds the item to the inventory.
func _pick_up(_player: Player) -> void:
	if Inventory.add_item(Inventory.prep_item(self)):
		interaction.enabled = false
		queue_free()
	else:
		MessageManager.show_warning("Inventory is full!")
