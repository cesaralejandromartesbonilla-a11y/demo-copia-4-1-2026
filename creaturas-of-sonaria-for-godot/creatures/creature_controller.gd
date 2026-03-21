extends CharacterBody3D

# --- Biología y Estadísticas ---
@export_group("Necesidades y Vida")
@export var max_health: float = 100.0
@export var max_energy: float = 100.0
@export var max_hunger: float = 100.0
@export var max_thirst: float = 100.0

@export var hunger_drain: float = 0.5   
@export var thirst_drain: float = 0.8 
@export var damage_from_starvation: float = 2.0 # Cuánta vida pierdes por segundo sin comida/agua

@export var growth_speed: float = 0.01 
@export var diet: CreatureData.DietType = CreatureData.DietType.OMNIVORE

var current_health: float
var current_energy: float
var current_hunger: float
var current_thirst: float
var growth_percent: float = 0.01
var is_dead: bool = false

# --- Movimiento ---
@export_group("Movimiento")
@export var base_speed: float = 5.0
@export var sprint_multiplier: float = 2.0 # Correr es el doble de rápido
@export var energy_drain_sprint: float = 15.0 # Energía gastada por segundo al correr
@export var energy_recover: float = 5.0 # Energía recuperada por segundo al caminar/parar
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.003

# Referencias
@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var interaction_area: Area3D = get_node_or_null("InteractionArea")
@onready var gui: Control = get_tree().root.find_child("CreatureGUI", true, false)
@onready var game_over_menu = get_tree().root.find_child("GameOverLayer", true, false)


func _ready() -> void:
	current_health = max_health
	current_energy = max_energy
	current_hunger = max_hunger
	current_thirst = max_thirst
	update_visual_scale()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	if not interaction_area:
		push_error("¡OJO! No encontré el nodo InteractionArea.")

func _unhandled_input(event: InputEvent) -> void:
	if is_dead: return # Si está muerto, no se mueve la cámara ni come
	
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		spring_arm.rotate_x(-event.relative.y * mouse_sensitivity)
		spring_arm.rotation.x = clamp(spring_arm.rotation.x, deg_to_rad(-45), deg_to_rad(45))


	if event.is_action_pressed("press_f12"):
		quick_save()
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		
	if event.is_action_pressed("press_e") and interaction_area:
		try_interact()

func _physics_process(delta: float) -> void:
	if is_dead:
		# Si está muerto, solo aplicamos gravedad
		if not is_on_floor():
			velocity += get_gravity() * delta
		move_and_slide()
		return
		
	# 1. Drenaje de Hambre y Sed
	current_hunger = max(0.0, current_hunger - hunger_drain * delta)
	current_thirst = max(0.0, current_thirst - thirst_drain * delta)
	
	# 2. Daño por inanición/deshidratación
	if current_hunger <= 0.0 or current_thirst <= 0.0:
		current_health -= damage_from_starvation * delta
		if current_health <= 0.0:
			die()
	
	# 3. Crecimiento (Solo si tiene comida, agua y está vivo)
	if current_hunger > 15.0 and current_thirst > 15.0 and growth_percent < 1.0:
		growth_percent += growth_speed * delta
		update_visual_scale()

	# 4. Movimiento y Energía
	handle_movement(delta)
	
	# 5. UI
	if gui:
		gui.update_ui(current_health, max_health, current_hunger, max_hunger, current_thirst, max_thirst, current_energy, max_energy, growth_percent)

func handle_movement(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("press_space") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("press_a", "press_d", "press_w", "press_s")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	# Lógica de Correr (Sprint)
	var is_sprinting = Input.is_action_pressed("press_shift") and current_energy > 0 and direction != Vector3.ZERO
	var current_speed = base_speed * sprint_multiplier if is_sprinting else base_speed
	
	if is_sprinting:
		current_energy = max(0.0, current_energy - energy_drain_sprint * delta)
	else:
		current_energy = min(max_energy, current_energy + energy_recover * delta)
	
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	move_and_slide()

func try_interact() -> void:
	var bodies = interaction_area.get_overlapping_areas()
	var interacted = false
	
	for body in bodies:
		if body.is_in_group("planta"):
			if diet == CreatureData.DietType.HERBIVORE or diet == CreatureData.DietType.OMNIVORE:
				if body.is_in_group("podrido"):
					eat(5.0)
					current_thirst -= 10.0 
					current_health -= 5.0 # Daño extra por podrido
				else:
					eat(20.0)
				interacted = true

		elif body.is_in_group("carne"):
			if diet == CreatureData.DietType.CARNIVORE or diet == CreatureData.DietType.OMNIVORE:
				if body.is_in_group("podrido"):
					eat(10.0)
					current_thirst -= 15.0 
					current_health -= 5.0
				else:
					eat(30.0)
				interacted = true

		elif body.is_in_group("agua"):
			drink(25.0)
			interacted = true
			
		elif body.is_in_group("agua_contaminada"):
			drink(15.0)
			current_health -= 10.0 # Te enfermas
			interacted = true
			
		if interacted: break

func eat(amount: float) -> void:
	current_hunger = min(max_hunger, current_hunger + amount)

func drink(amount: float) -> void:
	current_thirst = min(max_thirst, current_thirst + amount)

func update_visual_scale() -> void:
	scale = Vector3.ONE * growth_percent

func die() -> void:
	if is_dead: return
	is_dead = true
	
	# Animación simple de caída
	var tween = create_tween()
	tween.tween_property(self, "rotation:x", deg_to_rad(90), 0.5)
	
	# Esperar un momento antes de mostrar el menú
	await get_tree().create_timer(1.5).timeout
	
	if game_over_menu:
		game_over_menu.show_menu()
	else:
		print("Error: No se encontró el menú de Game Over")
	#get_tree().quit()

func apply_stats(data: CreatureData) -> void:
	max_hunger = data.max_hunger
	max_thirst = data.max_thirst
	growth_speed = data.growth_speed
	base_speed = data.base_speed
	
	if "diet" in data: diet = data.diet
	
	current_hunger = max_hunger
	current_thirst = max_thirst
	current_health = max_health
	current_energy = max_energy

func quick_save() -> void:
	if not is_dead:
		InventoryManager.save_game(self)
