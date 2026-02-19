extends Label

func _ready() -> void:
	# Conecta a la señal del GameManager para actualizarse
	GameManager.timer_updated.connect(_on_timer_updated)
	# Muestra el tiempo inicial
	_update_display(GameManager.time_remaining)

func _on_timer_updated(time_left: float) -> void:
	_update_display(time_left)

func _update_display(time_seconds: float) -> void:
	# Convierte los segundos a formato MM:SS
	var minutes: int = int(time_seconds) / 60
	var seconds: int = int(time_seconds) % 60
	text = "%02d:%02d" % [minutes, seconds]
