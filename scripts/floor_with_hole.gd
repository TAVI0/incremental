extends StaticBody3D

@onready var csg_combiner: CSGCombiner3D = $CSGCombiner3D
@onready var floor_box: CSGBox3D = $CSGCombiner3D/FloorBox
@onready var hole_csg: CSGCylinder3D = $CSGCombiner3D/HoleCylinder
@onready var depth_cylinder: MeshInstance3D = $DepthCylinder

func _ready() -> void:
	# Conectar a la señal de cambio de tamaño del pit
	GameManager.pit_size_changed.connect(_on_pit_size_changed)
	
	# Crear material para el floor
	_create_floor_material()
	
	# Configurar tamaño inicial del hueco
	_update_hole_size(GameManager.pit_radius)
	
	print("Floor con hueco creado - Radio del pit: %.1f" % GameManager.pit_radius)

func _create_floor_material() -> void:
	# Material para el floor CSG
	var floor_material = StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.55, 0.5, 0.45, 1.0)  # Color tierra/gris
	floor_material.roughness = 0.85
	floor_material.metallic = 0.0
	
	# Aplicar al FloorBox
	floor_box.material = floor_material

func _update_hole_size(radius: float) -> void:
	# Actualizar el radio del hueco CSG
	hole_csg.radius = radius
	print("Hueco actualizado - Nuevo radio: %.1f" % radius)

func _on_pit_size_changed(new_radius: float) -> void:
	_update_hole_size(new_radius)
	# También actualizar el cilindro de profundidad
	

func _update_depth_cylinder(new_radius: float) -> void:
	# Actualizar el radio del cilindro de profundidad
	if depth_cylinder.mesh is CylinderMesh:
		var mesh = depth_cylinder.mesh as CylinderMesh
		mesh.top_radius = new_radius
		mesh.bottom_radius = new_radius
		print("Cilindro de profundidad actualizado - Nuevo radio: %.1f" % new_radius)
