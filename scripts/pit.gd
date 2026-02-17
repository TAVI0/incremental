extends Area3D

# Script para el pozo donde caen las esferas
# Detecta items que entran y los destruye sumando puntos

@export var points_per_item: int = 1  # Puntos que da cada esfera

func _ready() -> void:
	# Conecta la señal de detección de cuerpos
	body_entered.connect(_on_body_entered)
	print("Pozo activado - esperando esferas...")

# Se ejecuta cuando algo entra al área del pozo
func _on_body_entered(body: Node3D) -> void:
	print("algo ingreso")
	# Verifica que sea un RigidBody3D del grupo "item"
	if body is RigidBody3D and body.is_in_group("item"):
		print("¡Esfera capturada en el pozo!")
		
		# Suma puntos al GameManager
		GameManager.add_points(points_per_item)
		
		# Destruye la esfera
		body.queue_free()
