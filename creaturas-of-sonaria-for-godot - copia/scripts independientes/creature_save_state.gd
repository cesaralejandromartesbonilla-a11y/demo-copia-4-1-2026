extends Resource
class_name CreatureSaveState

@export var template: CreatureData
@export var current_health: float
@export var current_hunger: float
@export var current_thirst: float
@export var growth_percent: float
@export var global_position: Vector3
@export var global_rotation: Vector3

# ESTA ES LA VARIABLE QUE FALTABA
@export var save_date: String 
