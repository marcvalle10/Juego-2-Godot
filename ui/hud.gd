extends CanvasLayer

@onready var player_bar: ProgressBar = $Control/PlayerBar
@onready var enemy_bar: ProgressBar = $Control/EnemyBar
@onready var popup_panel: Panel = $Control/PopupPanel
@onready var info_label: Label = $Control/PopupPanel/TitleLabel
@onready var hint_label: Label = $Control/PopupPanel/HintLabel

func set_player_health(current: int, maximum: int) -> void:
	player_bar.max_value = maximum
	player_bar.value = current
	$Control/PlayerBar/Label.text = "Jugador: %d / %d" % [current, maximum]

func set_enemy_health(current: int, maximum: int) -> void:
	enemy_bar.max_value = maximum
	enemy_bar.value = current
	$Control/EnemyBar/Label.text = "Enemigo: %d / %d" % [current, maximum]

func show_message(text: String) -> void:
	info_label.text = text
	popup_panel.visible = true
	hint_label.visible = true

func hide_message() -> void:
	popup_panel.visible = false
	hint_label.visible = false
