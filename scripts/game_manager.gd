extends Node

# GameManager - Singleton para gestionar el estado global del juego
# Este script debe configurarse como Autoload en Project Settings

# Variables de estado del juego
var score: int = 0  # Puntuación total acumulada
var is_paused: bool = false  # Estado de pausa del juego

# Señales para notificar cambios
signal score_changed(new_score: int)
signal pause_toggled(paused: bool)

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

# Alterna el estado de pausa del juego
func toggle_pause() -> void:
	is_paused = !is_paused
	get_tree().paused = is_paused
	pause_toggled.emit(is_paused)
	print("Juego pausado: ", is_paused)
