extends Node2D

@onready var player = $Player
@onready var enemy = $Enemy
@onready var hud = $HUD

var game_over: bool = false

func _ready() -> void:
    player.health_changed.connect(_on_player_health_changed)
    player.died.connect(_on_player_died)
    enemy.health_changed.connect(_on_enemy_health_changed)
    enemy.died.connect(_on_enemy_died)

    hud.hide_message()
    hud.set_player_health(player.health, player.max_health)
    hud.set_enemy_health(enemy.health, enemy.max_health)

func _process(_delta: float) -> void:
    if game_over and Input.is_key_pressed(KEY_ENTER):
        get_tree().reload_current_scene()

func _on_player_health_changed(current: int, maximum: int) -> void:
    hud.set_player_health(current, maximum)

func _on_enemy_health_changed(current: int, maximum: int) -> void:
    hud.set_enemy_health(current, maximum)

func _on_player_died() -> void:
    if game_over:
        return
    game_over = true
    hud.show_message("DERROTA")

func _on_enemy_died() -> void:
    if game_over:
        return
    game_over = true
    hud.show_message("VICTORIA")
