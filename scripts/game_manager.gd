extends Node

# GameManager - Singleton para gestionar el estado global del juego
# Este script debe configurarse como Autoload en Project Settings

# Variables de estado del juego
var score: int = 0  # Puntuación total acumulada
var is_paused: bool = false  # Estado de pausa del juego

# Variables del temporizador
@export var initial_time: float = 30.0  # Tiempo inicial en segundos (fácil de modificar)
var time_remaining: float = 0.0  # Tiempo restante

# Variables de mejoras (upgrades)
var items_per_spawn: int = 1  # Cantidad de items que spawnea el generador
var spawn_interval: float = 5.0  # Intervalo de spawneo en segundos
var pit_radius: float = 1.5  # Radio del hueco del pit

# Señales para notificar cambios
signal pit_size_changed(new_radius: float)
signal score_changed(new_score: int)
signal pause_toggled(paused: bool)
signal timer_updated(time_left: float)
signal time_ended()  # Se dispara cuando el tiempo llega a 0

func _ready() -> void:
	# Inicializa el juego
	print("GameManager iniciado")
	score = 0
	time_remaining = initial_time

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

# Actualiza el temporizador cada frame
func _process(delta: float) -> void:
	if not is_paused and time_remaining > 0:
		time_remaining -= delta
		if time_remaining <= 0:
			time_remaining = 0
			time_ended.emit()
			is_paused = true  # Pausa automática cuando termina el tiempo
			get_tree().paused = true  # Pausa el árbol de escenas
		timer_updated.emit(time_remaining)

# Reinicia el temporizador y limpia el nivel
func restart_round() -> void:
	time_remaining = initial_time
	is_paused = false
	get_tree().paused = false  # Reanuda el juego
	# Eliminar todos los items del suelo
	_clear_all_items()
	print("Nueva ronda iniciada!")

# Limpia todos los items de la escena
func _clear_all_items() -> void:
	var items = get_tree().get_nodes_in_group("item")
	for item in items:
		item.queue_free()

# Compra una mejora si hay suficientes puntos
func try_purchase_upgrade(upgrade_name: String, cost: int) -> bool:
	if score >= cost:
		score -= cost
		score_changed.emit(score)
		_apply_upgrade(upgrade_name)
		print("Mejora comprada: %s | Puntos restantes: %d" % [upgrade_name, score])
		return true
	else:
		print("No hay suficientes puntos para %s (Necesitas %d, tienes %d)" % [upgrade_name, cost, score])
		return false

# Aplica el efecto de una mejora
func _apply_upgrade(upgrade_name: String) -> void:
	match upgrade_name:
		"double_spawn":
			items_per_spawn += 1
			print("Ahora se generan %d items por spawn" % items_per_spawn)
		"faster_spawn":
			spawn_interval = max(1.0, spawn_interval - 1.0)  # Reduce 1 segundo, mínimo 1s
			print("Intervalo de spawneo reducido a %.1f segundos" % spawn_interval)
		"extra_time":
			initial_time += 5.0  # Añade 5 segundos al tiempo inicial
			print("Tiempo de ronda aumentado a %.0f segundos" % initial_time)
		"bigger_pit":
			pit_radius += 0.5  # Incrementa el radio en 0.5
			pit_size_changed.emit(pit_radius)
			print("Radio del hueco aumentado a %.1f" % pit_radius)
