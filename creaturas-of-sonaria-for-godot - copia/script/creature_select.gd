extends Control

@export var all_creatures: Array[CreatureData] = []
@onready var list_container = $MarginContainer/VBoxContainer/ButtonsContainer/CreatureListContainer

func _ready():
	update_inventory()

func update_inventory():
	for child in list_container.get_children(): child.queue_free()
	
	for creature in all_creatures:
		# SOLO mostramos las que YA están compradas
		if InventoryManager.is_unlocked(creature):
			var btn = Button.new()
			var suffix = " (Continuar)" if InventoryManager.has_save_file(creature) else " (Nuevo)"
			btn.text = creature.creature_name + suffix
			btn.pressed.connect(func(): _on_select(creature))
			list_container.add_child(btn)

func _on_select(creature: CreatureData):
	if InventoryManager.has_save_file(creature):
		# Si hay archivo, carga la posición, hambre, etc.
		InventoryManager.load_creature_save(creature)
	else:
		# Si no hay archivo, inicia desde cero (set_selected_creature)
		InventoryManager.set_selected_creature(creature)
	
	# Cambia a la escena del mundo
	get_tree().change_scene_to_file("res://ecenas/world.tscn")
