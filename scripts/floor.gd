extends StaticBody3D

# Script para el suelo con propiedades físicas

func _ready() -> void:
	# Configurar material físico del suelo
	var physics_mat = PhysicsMaterial.new()
	physics_mat.friction = 0.8  # Alta fricción para frenar las esferas
	physics_mat.bounce = 0.0    # Sin rebote en el suelo
	physics_material_override = physics_mat
