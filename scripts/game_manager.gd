extends Node

# GameManager - Singleton para gestionar el estado global del juego
# Este script debe configurarse como Autoload en Project Settings

# Variables de estado del juego
var score: int = 0  # Puntuación total acumulada

# Señales para notificar cambios
signal score_changed(new_score: int)

func _ready() -> void:
	# Inicializa el juego
	print("GameManager iniciado")
	score = 0

# Añade puntos al score total
func add_points(amount: int) -> void:
	score += amount
	print("Puntos ganados: +%d | Total: %d" % [amount, score])
	score_changed.emit(score)

# Reinicia el score (para futuras mejoras/reset)
func reset_score() -> void:
	score = 0
	score_changed.emit(score)
