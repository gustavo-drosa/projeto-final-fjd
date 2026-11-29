# extends CanvasLayer

# @onready var lives_label: Label = $MarginContainer/HBoxContainer/LivesLabel
# @onready var score_label: Label = $MarginContainer/HBoxContainer/ScoreLabel
# @onready var clue_label: Label = $MarginContainer/HBoxContainer/ClueLabel

# func _ready() -> void:
# 	GameManager.lives_changed.connect(update_lives)
# 	GameManager.score_changed.connect(update_score)
	
# 	# Atualização inicial
# 	update_lives(GameManager.current_lives)
# 	update_score(GameManager.current_score)

# func update_lives(new_lives: int) -> void:
# 	lives_label.text = "Vidas: " + str(new_lives)

# func update_score(new_score: int) -> void:
# 	score_label.text = "Pontuação: " + str(new_score)

# func set_clue_text(text: String) -> void:
# 	clue_label.text = "Dica: " + text

extends CanvasLayer

const TEX_LIFE_FULL: Texture2D = preload("res://assets/ui/Icon_04.png")
const TEX_LIFE_EMPTY: Texture2D = preload("res://assets/ui/Icon_09.png")

@onready var lives_container: HBoxContainer = $MarginContainer/TopBar/LivesContainer
@onready var score_label: Label = $MarginContainer/TopBar/ScoreContainer/ScoreLabel
@onready var hints_label: Label = $MarginContainer/BottomBar/PanelContainer/MarginContainer/HintsLabel

func _ready() -> void:
	GameManager.lives_changed.connect(_on_lives_changed)
	GameManager.score_changed.connect(_on_score_changed)
	
	# Sincroniza o estado inicial ao carregar a fase
	_on_lives_changed(GameManager.current_lives)
	_on_score_changed(GameManager.current_score)

func _on_lives_changed(new_lives: int) -> void:
	var icons := lives_container.get_children()
	for i in range(icons.size()):
		var icon := icons[i] as TextureRect
		if icon:
			icon.texture = TEX_LIFE_FULL if i < new_lives else TEX_LIFE_EMPTY

func _on_score_changed(new_score: int) -> void:
	score_label.text = str(new_score)

func set_hints(hints: Array[String]) -> void:
	var formatted_lines: Array[String] = []
	for i in range(hints.size()):
		formatted_lines.append("%d. %s" % [i + 1, hints[i]])
	hints_label.text = "\n".join(formatted_lines)
