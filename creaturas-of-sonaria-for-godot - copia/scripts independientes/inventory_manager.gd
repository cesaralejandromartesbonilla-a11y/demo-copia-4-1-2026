extends Node

const SAVE_DIR = "user://saves/"
const PLAYER_SAVE_PATH = "user://saves/player_profile.tres"

var player_data: PlayerData
var selected_creature: CreatureData = null
var current_save_state: CreatureSaveState = null

func _ready() -> void:
	_ensure_dir_exists()
	load_player_profile()

func _ensure_dir_exists():
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_absolute(SAVE_DIR)

func load_player_profile() -> void:
	if FileAccess.file_exists(PLAYER_SAVE_PATH):
		player_data = load(PLAYER_SAVE_PATH)
	else:
		player_data = PlayerData.new()
		save_player_profile()

func save_player_profile() -> void:
	ResourceSaver.save(player_data, PLAYER_SAVE_PATH)

# --- SISTEMA DE MONEDAS (El que faltaba) ---
func add_coins(amount: int) -> void:
	if player_data:
		player_data.coins += amount
		save_player_profile()
		print("Monedas añadidas. Total: ", player_data.coins)

func spend_coins(amount: int) -> bool:
	if player_data.coins >= amount:
		player_data.coins -= amount
		save_player_profile()
		return true
	return false

# --- SISTEMA DE TIENDA ---
func is_unlocked(creature: CreatureData) -> bool:
	return player_data.unlocked_creatures_paths.has(creature.resource_path)

func buy_creature(creature: CreatureData) -> bool:
	if player_data.coins >= creature.price:
		player_data.coins -= creature.price
		player_data.unlocked_creatures_paths.append(creature.resource_path)
		save_player_profile()
		return true
	return false

# --- GESTIÓN DE CRIATURAS Y GUARDADO ---
func set_selected_creature(creature: CreatureData) -> void:
	selected_creature = creature
	current_save_state = null 

func _get_save_path(creature: CreatureData) -> String:
	# Usamos el nombre del archivo para que Criatura 1 y 2 tengan archivos distintos
	var safe_name = creature.resource_path.get_file().get_basename()
	return SAVE_DIR + safe_name + "_save.tres"

func has_save_file(creature: CreatureData) -> bool:
	return FileAccess.file_exists(_get_save_path(creature))

func load_creature_save(creature: CreatureData) -> void:
	var path = _get_save_path(creature)
	if FileAccess.file_exists(path):
		current_save_state = load(path)
		selected_creature = current_save_state.template

func save_game(creature_node: CharacterBody3D) -> void:
	if not selected_creature: return
	
	var save = CreatureSaveState.new()
	save.template = selected_creature
	save.current_health = creature_node.current_health
	save.current_hunger = creature_node.current_hunger
	save.current_thirst = creature_node.current_thirst
	save.growth_percent = creature_node.growth_percent
	save.global_position = creature_node.global_position
	save.global_rotation = creature_node.rotation
	
	ResourceSaver.save(save, _get_save_path(selected_creature))

# --- BORRAR TODO ---
func reset_all_data() -> void:
	var dir = DirAccess.open(SAVE_DIR)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir():
				dir.remove(file_name)
			file_name = dir.get_next()
	
	player_data = PlayerData.new()
	save_player_profile()
	selected_creature = null
	current_save_state = null
