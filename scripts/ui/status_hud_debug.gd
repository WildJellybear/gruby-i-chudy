extends CanvasLayer
## Quick manual test for StatusHUD. Run this scene directly (F6).
## Damage / Heal affect the active character's stat.

@export var step: float = 10.0

@onready var hud: StatusHUD = $StatusHUD


func _ready() -> void:
	$Panel/Buttons/Swap.pressed.connect(_on_swap)
	$Panel/Buttons/Damage.pressed.connect(_change.bind(-step))
	$Panel/Buttons/Heal.pressed.connect(_change.bind(step))


func _on_swap() -> void:
	var other := StatusHUD.Character.CHUDY if hud.active_character == StatusHUD.Character.GRUBY \
			else StatusHUD.Character.GRUBY
	hud.set_active_character(other)


func _change(amount: float) -> void:
	var gauge := hud.get_gauge(hud.active_character)
	gauge.value += amount
