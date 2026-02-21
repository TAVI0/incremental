extends Area3D

# Script para el pozo donde caen las esferas
# Detecta items que entran y los destruye sumando puntos

@export var points_per_item: int = 1  # Puntos que da cada esfera
@export var deletion_depth: float = -10.0  # Profundidad a la que se eliminan los items

@onready var collision_shape: CollisionShape3D = $CollisionShape3D

func _ready() -> void:
	# Conecta la señal de detección de cuerpos
	body_entered.connect(_on_body_entered)
	
	# Conectar a cambios de tamaño del pit
	GameManager.pit_size_changed.connect(_on_pit_size_changed)
	
	# Configurar tamaño inicial
	_update_pit_size(GameManager.pit_radius)
	
	print("Pozo activado - Radio: %.1f | Profundidad eliminación: %.1f" % [GameManager.pit_radius, deletion_depth])

func _update_pit_size(radius: float) -> void:
	# Actualizar el radio del área de colisión
	if collision_shape.shape is CylinderShape3D:
		var shape = collision_shape.shape as CylinderShape3D
		shape.radius = radius
		print("Pit actualizado - Nuevo radio: %.1f" % radius)

func _on_pit_size_changed(new_radius: float) -> void:
	_update_pit_size(new_radius)

# Se ejecuta cuando algo entra al área del pozo
func _on_body_entered(body: Node3D) -> void:
	# Verifica que sea un RigidBody3D del grupo "item"
	if body is RigidBody3D and body.is_in_group("item"):
		# Marcar el item para ser vigilado
		if not body.has_meta("in_pit"):
			body.set_meta("in_pit", true)
			body.set_meta("entry_height", body.global_position.y)
			print("¡Esfera entró al pozo! Altura inicial: %.2f" % body.global_position.y)

func _process(_delta: float) -> void:
	# Verificar items que han caído lo suficiente
	var items = get_tree().get_nodes_in_group("item")
	for item in items:
		if item.has_meta("in_pit") and item is RigidBody3D:
			# Si el item cayó por debajo de la profundidad de eliminación
			if item.global_position.y < deletion_depth:
				var entry_height = item.get_meta("entry_height", 0.0)
				var distance_fallen = entry_height - item.global_position.y
				print("¡Esfera alcanzó el fondo! Cayó %.2f unidades" % distance_fallen)
				GameManager.add_points(points_per_item)
				item.queue_free()
