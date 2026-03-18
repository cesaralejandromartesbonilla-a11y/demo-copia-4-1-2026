extends Resource
class_name CreatureData

@export_group("Información Básica")
@export var creature_name: String = "Nueva Criatura"
@export var description: String = "Una criatura misteriosa."
@export var icon: Texture2D # El icono para el menú de selección

@export_group("Escena 3D")
# Aquí es donde vincularemos el archivo criatura1.tscn, criatura2.tscn, etc.
@export var creature_scene: PackedScene 

@export_group("Estadísticas Base")
@export var max_hunger: float = 100.0
@export var max_thirst: float = 100.0
@export var growth_speed: float = 0.01
@export var base_speed: float = 5.0
