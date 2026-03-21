extends Resource
class_name PlayerData

@export var coins: int = 200
# Guardamos las rutas de los .tres desbloqueados para que sea fácil de cargar
@export var unlocked_creatures_paths: Array[String] = []
