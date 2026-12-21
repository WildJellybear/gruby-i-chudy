class_name CharacterState
extends Resource

## World position of the character at the time of the snapshot.
@export var position: Vector2 = Vector2.ZERO

## Last facing direction of the character.
@export var facing_direction: Vector2 = Vector2.DOWN

## Vital stat value (Hunger for Gruby, Health for Chudy).
@export var vital_value: float = 100.0

## Matches Player.DefeatState (0 = NORMAL, 1 = EXHAUSTED, 2 = DEAD).
@export_enum("Normal", "Exhausted", "Dead") var defeat_state: int = 0
