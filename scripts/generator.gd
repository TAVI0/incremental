extends RigidBody3D

# Variables exportadas para configurar el spawneo
@export var spawn_interval: float = 5.0  # Intervalo de spawneo en segundos
@export var limit_items: int = 0  # Límite de items (0 = sin límite)
@export var spawn_variation: float = 0.5  # Variación aleatoria en X y Z

# Referencias
var item_scene: PackedScene
var spawn_timer: Timer
@onready var spawn_point = $spawn

func _ready() -> void:
	# Cargar la escena del item
	item_scene = load("res://scenes/Item.tscn")
	
	# Configurar el generador como estático
	freeze = true
	
	# Crear y configurar el timer para el spawneo
	spawn_timer = Timer.new()
	spawn_timer.wait_time = GameManager.spawn_interval  # Usa el intervalo del GameManager
	spawn_timer.one_shot = false
	spawn_timer.autostart = true
	add_child(spawn_timer)
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	
	# Spawnear el primer item inmediatamente
	_spawn_item()

func _process(_delta: float) -> void:
	# Actualiza el intervalo del timer si cambió en GameManager
	if spawn_timer.wait_time != GameManager.spawn_interval:
		spawn_timer.wait_time = GameManager.spawn_interval

func _on_spawn_timer_timeout() -> void:
	_spawn_item()

func _spawn_item() -> void:
	# Verificar si hay un límite y si se ha alcanzado
	if limit_items > 0:
		var current_items = get_tree().get_nodes_in_group("item")
		if current_items.size() >= limit_items:
			return  # No spawnear más items
	
	# Spawnear múltiples items según la mejora del GameManager
	var items_to_spawn = GameManager.items_per_spawn
	
	for i in range(items_to_spawn):
		# Instanciar el item
		var item = item_scene.instantiate()
		
		# Calcular posición con variación aleatoria
		var spawn_pos = spawn_point.global_position
		spawn_pos.x += randf_range(-spawn_variation, spawn_variation)
		spawn_pos.z += randf_range(-spawn_variation, spawn_variation)
		
		# Posicionar el item
		item.global_position = spawn_pos
		
		# Añadir el item a la escena
		get_tree().root.add_child(item)
