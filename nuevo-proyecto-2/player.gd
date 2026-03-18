extends CharacterBody3D

@export_group("Movimiento")
@export var speed := 8.0
@export var jump_height := 10.0
@export var rotation_speed := 12.0 # Qué tan rápido gira el personaje
@export var gravity := 25.0

@export_group("Cámara")
@export var mouse_sensitivity := 0.003
@export var min_pitch := -80.0 # Límite mirar abajo
@export var max_pitch := 60.0  # Límite mirar arriba
@export var zoom_speed := 0.5
@export var min_zoom := 2.0
@export var max_zoom := 10.0

# Referencias a los nodos hijos
@onready var camera_mount: Node3D = $CameraMount
@onready var spring_arm: SpringArm3D = $CameraMount/SpringArm3D
@onready var visuals: Node3D = $Visuals

func _ready() -> void:
	# Ocultamos el ratón al iniciar
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	# Aseguramos que el SpringArm no colisione con el propio jugador
	spring_arm.add_excluded_object(self.get_rid())

func _unhandled_input(event: InputEvent) -> void:
	# Click para capturar ratón si se perdió
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	# Tecla ESC para liberar ratón (útil para debug)
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# Movimiento de Cámara (Solo si el ratón está capturado)
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			# Rotación Horizontal (Y) - Giramos el soporte completo
			camera_mount.rotate_y(-event.relative.x * mouse_sensitivity)
			
			# Rotación Vertical (X) - Giramos solo el SpringArm
			spring_arm.rotate_x(-event.relative.y * mouse_sensitivity)
			
			# Limitamos la rotación vertical (Clamping)
			spring_arm.rotation.x = clamp(spring_arm.rotation.x, deg_to_rad(min_pitch), deg_to_rad(max_pitch))

		# Zoom con la rueda del ratón
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				spring_arm.spring_length -= zoom_speed
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				spring_arm.spring_length += zoom_speed
			spring_arm.spring_length = clamp(spring_arm.spring_length, min_zoom, max_zoom)

func _physics_process(delta: float) -> void:
	# 1. Aplicar Gravedad
	if not is_on_floor():
		velocity.y -= gravity * delta

	# 2. Salto
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_height

	# 3. Obtener Input de movimiento (WASD)
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	# 4. Calcular dirección relativa a la cámara
	# Esto es lo que hace que sea "Tipo Astroneer/Mario": 
	# "Adelante" es hacia donde mira la cámara, no el personaje.
	var direction := Vector3.ZERO
	
	if input_dir != Vector2.ZERO:
		# Obtenemos la dirección "Adelante" de la cámara
		var cam_forward = camera_mount.global_transform.basis.z
		var cam_right = camera_mount.global_transform.basis.x
		
		# Creamos el vector de dirección aplanado (sin Y)
		direction = (cam_forward * input_dir.y + cam_right * input_dir.x).normalized()
		direction.y = 0 # No queremos volar, solo movernos en XZ
		
		# 5. Rotación suave del personaje (Visuals)
		# Hacemos que el modelo mire hacia donde nos movemos
		var target_rotation = transform.looking_at(position + direction, Vector3.UP).basis
		visuals.global_transform.basis = visuals.global_transform.basis.slerp(target_rotation, rotation_speed * delta)
	
	# 6. Aplicar movimiento
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		# Frenado suave
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()
