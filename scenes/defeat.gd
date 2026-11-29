extends Control

@onready var score_label: Label = $VBoxContainer/ScoreLabel
@onready var retry_button: Button = $VBoxContainer/RetryButton
@onready var menu_button: Button = $VBoxContainer/MenuButton

func _ready() -> void:
	score_label.text = "Pontuação final: %d" % GameManager.current_score
	retry_button.pressed.connect(_on_retry_pressed)
	menu_button.pressed.connect(_on_menu_pressed)

func _on_retry_pressed() -> void:
	GameManager.reset_stats()
	get_tree().change_scene_to_file("res://scenes/level_1.tscn")

func _on_menu_pressed() -> void:
	GameManager.reset_stats()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")