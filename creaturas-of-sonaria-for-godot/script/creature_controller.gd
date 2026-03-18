extends CharacterBody3D

# --- Biología ---
@export_group("Necesidades")
@export var max_hunger: float = 100.0
@export var max_thirst: float = 100.0
@export var hunger_drain: float = 0.5   
@export var thirst_drain: float = 0.8   
@export var growth_speed: float = 0.01 

var current_hunger: float
var current_thirst: float
var growth_percent: float = 0.1

# --- Movimiento ---
@export_group("Movimiento")
@export var speed: float = 5.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.003

# Referencias
@onready var spring_arm: SpringArm3D = $SpringArm3D
# Usamos % si activaste "Access as Unique Name" o $ si es hijo directo
@onready var interaction_area: Area3D = get_node_or_null("InteractionArea")
@onready var gui: Control = get_tree().root.find_child("CreatureGUI", true, false)

func _ready() -> void:
	current_hunger = max_hunger
	current_thirst = max_thirst
	update_visual_scale()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	if not interaction_area:
		push_error("el nodo InteractionArea no encontrado")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		spring_arm.rotate_x(-event.relative.y * mouse_sensitivity)
		spring_arm.rotation.x = clamp(spring_arm.rotation.x, deg_to_rad(-45), deg_to_rad(45))

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	# 1. Drenaje de Necesidades
	current_hunger = max(0.0, current_hunger - hunger_drain * delta)
	current_thirst = max(0.0, current_thirst - thirst_drain * delta)
	
	# 2. Lógica de Consumo (Solo si el área existe)
	if interaction_area:
		check_interactions(delta)
	
	# 3. Crecimiento
	if current_hunger > 15.0 and current_thirst > 15.0 and growth_percent < 1.0:
		growth_percent += growth_speed * delta
		update_visual_scale()

	# 4. Movimiento
	handle_movement(delta)
	
	# 5. UI
	if gui:
		gui.update_ui(current_hunger, max_hunger, growth_percent, current_thirst)

func handle_movement(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("press_space") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("press_a", "press_d", "press_w", "press_s")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()

func check_interactions(delta: float) -> void:
	# Obtenemos las áreas que están tocando nuestro sensor
	var bodies = interaction_area.get_overlapping_areas()
	
	for body in bodies:
		if body.is_in_group("comida"):
			current_hunger = min(max_hunger, current_hunger + 15.0 * delta)
		
		if body.is_in_group("agua"):
			current_thirst = min(max_thirst, current_thirst + 20.0 * delta)

func update_visual_scale() -> void:
	scale = Vector3.ONE * growth_percent

# Esta función la llama el mundo justo después de spawnear la criatura
func apply_stats(data: CreatureData) -> void:
	max_hunger = data.max_hunger
	max_thirst = data.max_thirst
	growth_speed = data.growth_speed
	speed = data.base_speed
	
	# Reiniciamos las barras al máximo al empezar
	current_hunger = max_hunger
	current_thirst = max_thirst
