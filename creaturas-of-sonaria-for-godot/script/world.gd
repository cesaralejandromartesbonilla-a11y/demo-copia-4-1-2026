extends Node

@onready var spawn_point: Marker3D = $SpawnPoint

func _ready() -> void:
	# 1. Verificamos si realmente elegimos una criatura en el menú
	if InventoryManager.selected_creature == null:
		print("Error: No hay ninguna criatura seleccionada en el InventoryManager.")
		# Opcional: Volver al menú si no hay selección
		# get_tree().change_scene_to_file("res://main_menu.tscn")
		return
	
	# 2. Obtenemos la escena (.tscn) guardada dentro de nuestro recurso (.tres)
	var creature_res: CreatureData = InventoryManager.selected_creature
	var creature_scene: PackedScene = creature_res.creature_scene
	
	if creature_scene:
		# 3. Instanciamos (creamos) la criatura
		var new_creature = creature_scene.instantiate()
		
		# 4. La posicionamos en el SpawnPoint
		new_creature.global_transform = spawn_point.global_transform
		
		# 5. La añadimos a la escena
		add_child(new_creature)
		
		# 6. (Opcional) Podemos pasarle las stats del .tres directamente si queremos
		# que cada especie tenga stats diferentes:
		if new_creature.has_method("apply_stats"):
			new_creature.apply_stats(creature_res)
			
		print("¡Spawn exitoso de: ", creature_res.creature_name, "!")
	else:
		print("Error: El recurso .tres no tiene una escena (.tscn) asignada.")
