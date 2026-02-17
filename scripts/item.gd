extends RigidBody3D

# Script básico para items agarrables
# El player maneja toda la lógica de grab/throw

func _ready() -> void:
	# Asegura que está en el grupo correcto
	add_to_group("item")
	
	# Configurar propiedades físicas
	var physics_mat = PhysicsMaterial.new()
	physics_mat.friction = 0.8  # Alta fricción para reducir el rodamiento
	physics_mat.bounce = 0.15   # Rebote ligero
	physics_material_override = physics_mat
	
	# Amortiguamiento para reducir el rodamiento
	linear_damp = 0.5   # Reduce la velocidad lineal (deslizamiento)
	angular_damp = 3.0  # Reduce la velocidad de rotación (rodamiento)
