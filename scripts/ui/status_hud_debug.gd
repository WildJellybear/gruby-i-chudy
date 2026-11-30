extends CanvasLayer
## Quick manual test for StatusHUD. Run this scene directly (F6).
## Damage / Heal affect the active character's stat (Game.player), or the gauge if none.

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


## Positive amount heals/feeds, negative damages/starves the active character.
func _change(amount: float) -> void:
	var p := Game.player
	if p == null:
		var gauge := hud.get_gauge(hud.active_character)
		gauge.value += amount
		return
	var stat := p.get_vital_stat()
	if stat is Hunger:
		if amount > 0.0:
			stat.feed(amount)
		else:
			stat.increase_hunger(-amount)
	elif stat is Health:
		if amount > 0.0:
			stat.heal(int(amount))
		else:
			stat.take_dmg(int(-amount))
