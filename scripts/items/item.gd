extends Resource
class_name Item

@export var name: String
@export_enum("Weapon", "Herb", "Meat", "Mixture") var type: String = "Herb"
@export var inv_icon: Texture2D
@export var stack_amount: int = 16
@export var item_path: String
@export var use_duration: float = 2.0
@export var effect_value: int = 20
