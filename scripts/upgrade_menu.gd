extends CanvasLayer

@onready var score_label: Label = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/ScoreLabel
@onready var double_spawn_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/UpgradeContainer/DoubleSpawnUpgrade/BuyButton
@onready var faster_spawn_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/UpgradeContainer/FasterSpawnUpgrade/BuyButton
@onready var extra_time_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/UpgradeContainer/ExtraTimeUpgrade/BuyButton
@onready var bigger_pit_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/UpgradeContainer/BiggerPitUpgrade/BuyButton

const DOUBLE_SPAWN_COST = 10
const FASTER_SPAWN_COST = 15
const EXTRA_TIME_COST = 5
const BIGGER_PIT_COST = 20

func _ready() -> void:
	hide()
	GameManager.time_ended.connect(_on_time_ended)
	GameManager.score_changed.connect(_on_score_changed)

func _on_time_ended() -> void:
	show_menu()

func _on_score_changed(new_score: int) -> void:
	score_label.text = "Puntos: %d" % new_score
	_update_button_states()

func _update_button_states() -> void:
	# Actualiza si los botones están habilitados según los puntos disponibles
	double_spawn_button.disabled = GameManager.score < DOUBLE_SPAWN_COST
	faster_spawn_button.disabled = GameManager.score < FASTER_SPAWN_COST
	extra_time_button.disabled = GameManager.score < EXTRA_TIME_COST
	bigger_pit_button.disabled = GameManager.score < BIGGER_PIT_COST

func show_menu() -> void:
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_update_button_states()
	score_label.text = "Puntos: %d" % GameManager.score

func hide_menu() -> void:
	hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_double_spawn_buy_pressed() -> void:
	if GameManager.try_purchase_upgrade("double_spawn", DOUBLE_SPAWN_COST):
		# La compra fue exitosa
		_update_button_states()

func _on_faster_spawn_buy_pressed() -> void:
	if GameManager.try_purchase_upgrade("faster_spawn", FASTER_SPAWN_COST):
		# La compra fue exitosa
		_update_button_states()

func _on_extra_time_buy_pressed() -> void:
	if GameManager.try_purchase_upgrade("extra_time", EXTRA_TIME_COST):
		# La compra fue exitosa
		_update_button_states()

func _on_bigger_pit_buy_pressed() -> void:
	if GameManager.try_purchase_upgrade("bigger_pit", BIGGER_PIT_COST):
		# La compra fue exitosa
		_update_button_states()

func _on_continue_button_pressed() -> void:
	hide_menu()
	GameManager.restart_round()
