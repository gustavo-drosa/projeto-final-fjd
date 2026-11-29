extends CharacterBody2D

@onready var dig_effect: AnimatedSprite2D = $DigEffect
@onready var ray_cast: RayCast2D = $RayCast2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

@export var tile_size: int = 16
@export var move_speed: float = 0.2

var initial_grid_position: Vector2i = Vector2i.ZERO
var grid_position: Vector2i = Vector2i.ZERO
var is_moving: bool = false
var move_tween: Tween

func _ready() -> void:
	grid_position = Vector2i(floor(position.x / tile_size), floor(position.y / tile_size))
	initial_grid_position = grid_position
	position = Vector2(grid_position * tile_size) + Vector2(tile_size, tile_size) * 0.5

	dig_effect.visible = false
	dig_effect.animation_finished.connect(func(): dig_effect.visible = false)
	
	GameManager.level_completed.connect(_on_dig_success)
	GameManager.lives_changed.connect(_on_lives_changed)




func _process(_delta: float) -> void:
	if GameManager.is_action_blocked:
		return

	# Permite resetar a qualquer momento (mesmo durante o deslocamento)
	if Input.is_action_just_pressed("resetar"):
		reset_position()
		return

	if is_moving:
		return

	var direction: Vector2i = Vector2i.ZERO

	if Input.is_action_just_pressed("move_norte"):
		direction = Vector2i.UP
	elif Input.is_action_just_pressed("move_sul"):
		direction = Vector2i.DOWN
	elif Input.is_action_just_pressed("move_leste"):
		direction = Vector2i.RIGHT
	elif Input.is_action_just_pressed("move_oeste"):
		direction = Vector2i.LEFT
	elif Input.is_action_just_pressed("cavar"):
		execute_dig()
		return

	if direction != Vector2i.ZERO:
		move_grid(direction)

func move_grid(direction: Vector2i) -> void:
	ray_cast.target_position = Vector2(direction * tile_size)
	ray_cast.force_raycast_update()
	print("Direção: ", direction, " | Colidiu?: ", ray_cast.is_colliding(), " | Com o quê?: ", ray_cast.get_collider())
	
	if ray_cast.is_colliding():
		return

	grid_position += direction
	var target_position = Vector2(grid_position * tile_size) + Vector2(tile_size, tile_size) * 0.5
	
	is_moving = true
	move_tween = create_tween()
	move_tween.tween_property(self, "position", target_position, move_speed)
	move_tween.finished.connect(func(): is_moving = false)

# func move_grid(direction: Vector2i) -> void:
# 	grid_position += direction
# 	var target_position = Vector2(grid_position * tile_size) + Vector2(tile_size, tile_size) * 0.5
	
# 	is_moving = true
# 	move_tween = create_tween()
# 	move_tween.tween_property(self, "position", target_position, move_speed)
# 	move_tween.finished.connect(func(): is_moving = false)

func reset_position() -> void:
	if move_tween and move_tween.is_valid():
		move_tween.kill()
	
	is_moving = false
	grid_position = initial_grid_position
	position = Vector2(initial_grid_position * tile_size) + Vector2(tile_size, tile_size) * 0.5

func execute_dig() -> void:
	print("Cavando em: ", grid_position, " | Tesouro está em: ", GameManager.treasure_grid_pos)
	GameManager.check_dig(grid_position)

func _on_dig_success() -> void:
	_play_dig_effect("dust")

func _on_lives_changed(new_lives: int) -> void:
	# Evita disparar o efeito caso reset_stats() restaure as vidas máximas
	if new_lives < GameManager.max_lives:
		_play_dig_effect("explosion")

func _play_dig_effect(anim_name: String) -> void:
	dig_effect.visible = true
	dig_effect.play(anim_name)