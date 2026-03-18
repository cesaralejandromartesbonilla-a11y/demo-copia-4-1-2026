extends Node

# Lista de todos los .tres que el jugador ha desbloqueado
@export var unlocked_creatures: Array[CreatureData] = []

# La criatura que el jugador ha elegido usar actualmente
var selected_creature: CreatureData = null

func _ready() -> void:
	# Cargamos las criaturas manualmente para probar
	var c1 = load("res://creatures/criatura1.tres")
	var c2 = load("res://creatures/creatura2.tres") # Si tienes una segunda
	
	if c1: unlocked_creatures.append(c1)
	if c2: unlocked_creatures.append(c2)
	
	# Para probar el sistema rápido, puedes cargar tus .tres manualmente aquí
	# Si ya tienes archivos creados, descomenta estas líneas y pon tus rutas reales:
	# unlocked_creatures.append(load("res://resources/criatura1.tres"))
	# unlocked_creatures.append(load("res://resources/criatura2.tres"))
	pass

func set_selected_creature(creature: CreatureData) -> void:
	selected_creature = creature
	print("Criatura seleccionada: ", selected_creature.creature_name)
