extends CharacterBody3D

# Exports - Variables editables desde el inspector
@export var SPEED = 5.0
@export var JUMP_VELOCITY = 4.5
@export var SENSIBILITY_MOUSE = 0.005
@export var PITCH_LIMIT = 89.0
@export var THROW_FORCE = 8.0  # Fuerza del lanzamiento al soltar item
@export var GRAB_DISTANCE = 2.0  # Distancia máxima para agarrar items

# Referencias a nodos hijos
@onready var camera: Camera3D = $Camera3D
@onready var hold_position: Node3D = $Camera3D/HoldPosition  # Punto donde flotan items agarrados
@onready var interaction_ray: RayCast3D = $Camera3D/InteractionRay  # Ray para detectar items

# Variables de estado
var pitch = 0.0  # Rotación vertical acumulada de la cámara
var held_item: RigidBody3D = null  # Item actualmente en mano (null si no hay)
var last_camera_position = Vector3.ZERO  # Posición previa para calcular velocidad

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED  # Oculta cursor
	last_camera_position = camera.global_position

# Maneja inputs que no son de movimiento
func _unhandled_input(event: InputEvent) -> void:
	# ESC para pausar el juego
	if event.is_action_pressed("ui_cancel"):
		GameManager.toggle_pause()
	
	# Clicks del mouse
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_handle_interaction()  # Clic izquierdo: agarrar/soltar item
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED  # Cualquier otro clic captura cursor
		
	# Movimiento del mouse para rotar cámara (solo si no está pausado)
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * SENSIBILITY_MOUSE)  # Rotación horizontal del player
		pitch -= event.relative.y * SENSIBILITY_MOUSE  # Acumula rotación vertical
		pitch = clamp(pitch, deg_to_rad(-PITCH_LIMIT), deg_to_rad(PITCH_LIMIT))  # Limita a ±89°
		camera.rotation.x = pitch  # Aplica rotación solo a cámara

# Decide si agarrar o soltar item según estado actual
func _handle_interaction() -> void:
	if held_item == null:
		_try_grab()  # No tiene item: intenta agarrar
	else:
		_throw_item()  # Tiene item: lo suelta

# Intenta agarrar un item apuntado por el raycast
func _try_grab() -> void:
	if interaction_ray.is_colliding():
		var collider = interaction_ray.get_collider()
		# Verifica que sea RigidBody3D y esté en grupo "item"
		if collider is RigidBody3D and collider.is_in_group("item"):
			held_item = collider
			held_item.freeze = true  # Congela física mientras lo sostiene
			
			# Reparenta item a HoldPosition
			held_item.get_parent().remove_child(held_item)
			hold_position.add_child(held_item)
			held_item.position = Vector3.ZERO  # Resetea posición local
			held_item.rotation = Vector3.ZERO  # Resetea rotación local

# Suelta el item con física realista
func _throw_item() -> void:
	if held_item == null:
		return
	
	# Calcula velocidad actual de la cámara (para efecto de inercia)
	var camera_velocity = (camera.global_position - last_camera_position) / get_physics_process_delta_time()
	
	# Desparentar item y moverlo al root de la escena
	hold_position.remove_child(held_item)
	get_tree().root.add_child(held_item)
	held_item.global_position = hold_position.global_position  # Mantiene posición global
	held_item.global_rotation = hold_position.global_rotation  # Mantiene rotación global
	
	held_item.freeze = false  # Reactiva física
	
	# Aplica velocidad: inercia de cámara + impulso hacia adelante
	var throw_direction = -camera.global_transform.basis.z  # Vector adelante de cámara
	held_item.linear_velocity = camera_velocity + throw_direction * THROW_FORCE
	
	# Spin aleatorio para realismo
	held_item.angular_velocity = Vector3(randf_range(-2, 2), randf_range(-2, 2), randf_range(-2, 2))
	
	held_item = null  # Libera referencia

# Loop de física: movimiento, gravedad, salto
func _physics_process(delta: float) -> void:
	# Aplica gravedad si no está en el suelo
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Salto con espacio
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	# Movimiento WASD relativo a donde mira
	var input_dir := Input.get_vector("a_left", "d_right", "w_up", "s_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		# Desaceleración gradual
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
	move_and_slide()
	
	# Guarda posición para siguiente frame (cálculo de velocidad)
	last_camera_position = camera.global_position
