extends Control

@export_file("*.tscn") var main_menu_path: String = "res://ecenas/main_menu.tscn"
@export_file("*.tscn") var world_path: String = "res://ecenas/node.tscn"

@onready var back_button: Button = $MarginContainer/VBoxContainer/ButtonsContainer/ExitButton
@onready var spawn_button: Button = $MarginContainer/VBoxContainer/ButtonsContainer/PlayButton
@onready var creature_list_container: Container = $MarginContainer/VBoxContainer/ButtonsContainer/CreatureListContainer
@onready var name_label: Label = $MarginContainer/VBoxContainer/ButtonsContainer/VBoxContainer/NameLabel 

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	if back_button:
		back_button.pressed.connect(_on_back_pressed)
	
	if spawn_button:
		spawn_button.pressed.connect(_on_spawn_pressed)
		spawn_button.disabled = true # Desactivado hasta que elijas una criatura
		
	populate_creature_list()

func populate_creature_list() -> void:
	# Limpiamos botones viejos por si acaso
	for child in creature_list_container.get_children():
		child.queue_free()
		
	# Creamos un botón por cada .tres en el inventario global
	for creature_data in InventoryManager.unlocked_creatures:
		var btn = Button.new()
		btn.text = creature_data.creature_name
		if creature_data.icon:
			btn.icon = creature_data.icon
			btn.expand_icon = true
			btn.custom_minimum_size = Vector2(64, 64)
		
		# Conectamos el botón para que al presionarlo, seleccione esta criatura
		btn.pressed.connect(func(): _on_creature_selected(creature_data))
		
		creature_list_container.add_child(btn)

func _on_creature_selected(creature: CreatureData) -> void:
	# Guardamos la elección en el Autoload Global
	InventoryManager.set_selected_creature(creature)
	
	# Actualizamos la Interfaz
	if name_label:
		name_label.text = "Seleccionada: " + creature.creature_name
		
	# Activamos el botón para entrar al mundo
	if spawn_button:
		spawn_button.disabled = false

func _on_back_pressed() -> void:
	if main_menu_path != "":
		get_tree().change_scene_to_file(main_menu_path)

func _on_spawn_pressed() -> void:
	if world_path != "":
		get_tree().change_scene_to_file(world_path)
