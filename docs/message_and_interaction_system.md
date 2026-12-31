# Message and interaction system

## Responsibilities

| File | Responsibility |
| --- | --- |
| `resources/messages/message_preset.gd` | Reusable configuration: content, icon, colors, layout, base opacity, lifetime and fade duration. |
| `resources/messages/presets/*.tres` | Ready-made styles for notifications and hints. |
| `scenes/ui/message_box.tscn` | Visual node hierarchy of a single message. |
| `scripts/ui/message_box.gd` | Applies presets, resolves keyboard labels, wraps text, and animates opacity. |
| `globals/message_manager.gd` | Creates boxes, maintains UI layers, stacks global messages, starts timers and clears messages on level changes. |
| `scripts/components/interaction_component.gd` | Defines an interaction's action, hint and callbacks. Forwards range enter and exit events to InteractionManager. |
| `globals/interaction_manager.gd` | Tracks nearby interactions separately for each player, checks availability, orders candidates by distance, positions hints and routes input per action. |
| `scripts/ui/ui_layers.gd` | Central definition of UI canvas layers and message drawing priorities. |

`MessageManager` and `InteractionManager` are autoloads; also keep MessageManager before InteractionManager

## Global notifications

```gdscript
MessageManager.show_message("This passage is blocked.")
MessageManager.show_error("Not enough items!")
MessageManager.show_warning("Inventory is full!")
MessageManager.show_success("Building repaired!")
```

 - Global messages stack at the bottom center, above inventory.
 - Max 3 messages at the time

Created presets so far (you can add new ones also i dont know how to edit them in godot? so vs code or smth :3):

| Preset | Default lifetime | Intended use |
| --- | --- | --- |
| `default.tres` | 3 seconds | Neutral information |
| `error.tres` | 4 seconds | Failed actions or unmet requirements |
| `warning.tres` | 3 seconds | Warnings and gameplay limitations |
| `success.tres` | 2.5 seconds | Completed actions |
| `interaction.tres` | No automatic dismissal | World interaction hints |


## Add a world interaction

Example: a chest scene with an `Area2D`, a collision shape, and a collision mask that detects players (player layer 2 in this project). Connect the area's `body_entered` and `body_exited` signals to the owner script.

```gdscript
extends Node2D

@export var hint_offset: Vector2 = Vector2(0, -8)
@export var hint_preset: MessagePreset

var interaction: InteractionComponent
var is_open: bool = false

func _ready() -> void:
    interaction = InteractionComponent.new()
    interaction.configure(&"interact", "Open chest", _open_chest, _can_open_chest)
    interaction.hint_offset = hint_offset
    interaction.message_preset = hint_preset
    add_child(interaction)

func _can_open_chest(_player: Player) -> bool:
    return not is_open

func _open_chest(_player: Player) -> void:
    is_open = true
    MessageManager.show_success("Chest opened!")

func _on_interaction_area_body_entered(body: Node2D) -> void:
    interaction.player_entered(body)

func _on_interaction_area_body_exited(body: Node2D) -> void:
    interaction.player_exited(body)
```