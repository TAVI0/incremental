extends CanvasLayer

func _ready() -> void:
	hide()
	GameManager.pause_toggled.connect(_on_pause_toggled)

func _on_resume_button_pressed() -> void:
	GameManager.toggle_pause()

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _on_pause_toggled(paused: bool) -> void:
	if paused:
		show_menu()
	else:
		hide_menu()

func show_menu() -> void:
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func hide_menu() -> void:
	hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
