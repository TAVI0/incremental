extends Label

# UI del contador de puntos
# Se conecta al GameManager para actualizarse automáticamente

func _ready() -> void:
	# Conecta a la señal del GameManager
	GameManager.score_changed.connect(_on_score_changed)
	
	# Muestra el score inicial
	_update_text(GameManager.score)

# Actualiza el texto cuando cambia el score
func _on_score_changed(new_score: int) -> void:
	_update_text(new_score)

# Formatea y actualiza el texto del label
func _update_text(score: int) -> void:
	text = "Puntos: %d" % score
