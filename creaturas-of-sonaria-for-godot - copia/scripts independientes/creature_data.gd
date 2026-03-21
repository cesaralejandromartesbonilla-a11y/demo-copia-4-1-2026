extends Resource
class_name CreatureData

# Definimos los tipos de dieta disponibles
enum DietType { HERBIVORE, CARNIVORE, OMNIVORE }

@export_group("Información Básica")
@export var creature_name: String = "Nueva Criatura"
@export var description: String = "Una criatura misteriosa."
@export var icon: Texture2D

@export_group("Escena 3D")
@export var creature_scene: PackedScene 

@export_group("Estadísticas Base")
@export var diet: DietType = DietType.OMNIVORE # Omnívoro por defecto
@export var max_hunger: float = 100.0
@export var max_thirst: float = 100.0
@export var growth_speed: float = 0.01
@export var base_speed: float = 5.0
@export var price: int = 50 
