extends Node

@onready var spawn_point: Marker3D = $SpawnPoint

func _ready() -> void:
	if InventoryManager.selected_creature == null:
		return
	
	# 1. Instanciamos la escena base
	var creature_scene = InventoryManager.selected_creature.creature_scene.instantiate()
	add_child(creature_scene)
	
	# 2. ¿Hay datos guardados?
	if InventoryManager.current_save_state != null:
		load_creature_data(creature_scene, InventoryManager.current_save_state)
	else:
		# Es una criatura nueva, usamos stats de la plantilla (.tres original)
		creature_scene.global_transform = spawn_point.global_transform
		creature_scene.apply_stats(InventoryManager.selected_creature)

func load_creature_data(creature: CharacterBody3D, save: CreatureSaveState) -> void:
	# Aplicamos los stats dinámicos
	creature.current_health = save.current_health
	creature.current_hunger = save.current_hunger
	creature.current_thirst = save.current_thirst
	creature.growth_percent = save.growth_percent
	
	# Aplicamos posición y rotación
	creature.global_position = InventoryManager.current_save_state.global_position
	creature.rotation = InventoryManager.current_save_state.global_rotation
	
	# Limpiamos el estado de carga para que no se repita
	InventoryManager.current_save_state = null
	print("Instancia cargada con éxito.")
