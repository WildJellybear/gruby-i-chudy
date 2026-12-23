extends CharacterBody2D
## NPC that opens a dialogue through a shared world interaction.

## Local anchor offset for the hint; configurable per scene instance.
@export var hint_offset: Vector2 = Vector2(0, -10)

var interaction: InteractionComponent


func _ready() -> void:
	interaction = InteractionComponent.new()

	interaction.configure(
		&"interact",
		"Talk",
		_start_dialogue,
		_can_talk
	)

	interaction.hint_offset = hint_offset

	add_child(interaction)


func _can_talk(_player: Player) -> bool:
	return (
		is_instance_valid(UiManager.dialogue_box)
		and not UiManager.dialogue_box.is_active
	)


func _start_dialogue(_player: Player) -> void:
	interact()


func interact() -> void:
	var lines: Array[String] = [
		"Welcome to the village!",
		"Watch out for monsters in the forest to the north."
	]

	UiManager.dialogue_box.start_dialogue(
		"Village Guard",
		lines
	)


func _on_interaction_area_body_entered(body: Node2D) -> void:
	interaction.player_entered(body)


func _on_interaction_area_body_exited(body: Node2D) -> void:
	interaction.player_exited(body)
