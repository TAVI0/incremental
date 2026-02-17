extends RigidBody3D

# Script básico para items agarrables
# El player maneja toda la lógica de grab/throw

func _ready() -> void:
	# Asegura que está en el grupo correcto
	add_to_group("item")
