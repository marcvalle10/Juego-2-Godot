extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal died

const SHEET: Texture2D = preload("res://assets/sprites/hooded_sheet.png")
const FRAME_IDLE_A := Rect2(18, 108, 43, 75)
const FRAME_IDLE_B := Rect2(191, 198, 45, 72)
const FRAME_MOVE_A := Rect2(18, 454, 43, 75)
const FRAME_MOVE_B := Rect2(102, 462, 48, 64)
const FRAME_ATTACK_FAST := Rect2(275, 446, 47, 75)
const FRAME_ATTACK_STRONG := Rect2(191, 448, 42, 76)
const FRAME_ATTACK_SPECIAL := Rect2(361, 701, 75, 87)
const FRAME_HIT := Rect2(18, 713, 43, 75)
const FRAME_DEAD := Rect2(609, 672, 78, 30)
const FRAME_JUMP := Rect2(102, 544, 44, 72)

@export var speed: float = 135.0
@export var gravity: float = 1600.0
@export var max_health: int = 100
@export var chase_range: float = 380.0
@export var attack_range: float = 74.0
@export var cooldown_min: float = 1.1
@export var cooldown_max: float = 2.1
@export var jump_velocity: float = -500.0
@export var jump_interval_min: float = 1.2
@export var jump_interval_max: float = 2.2

@onready var state_machine: StateMachine = $StateMachine
@onready var hurtbox: Area2D = $Hurtbox

var player_ref: CharacterBody2D = null
var health: int = 100
var facing: int = -1
var control_locked: bool = false
var is_dead: bool = false
var invuln_time: float = 0.0
var visual_state: String = "idle"
var jump_cooldown: float = 0.0

var current_attack_name: String = ""
var current_attack_damage: int = 0
var current_attack_duration: float = 0.55
var current_attack_knockback: Vector2 = Vector2.ZERO

func _ready() -> void:
	randomize()
	health = max_health
	hurtbox.add_to_group("enemy_hurtbox")
	jump_cooldown = randf_range(jump_interval_min, jump_interval_max)

	var found_player: Node = get_tree().get_first_node_in_group("player")
	if found_player is CharacterBody2D:
		player_ref = found_player as CharacterBody2D

	state_machine.init(self)
	emit_signal("health_changed", health, max_health)
	queue_redraw()

func _process(delta: float) -> void:
	if invuln_time > 0.0:
		invuln_time = max(invuln_time - delta, 0.0)
		queue_redraw()

	jump_cooldown = max(jump_cooldown - delta, 0.0)

	if player_ref == null:
		var found_player: Node = get_tree().get_first_node_in_group("player")
		if found_player is CharacterBody2D:
			player_ref = found_player as CharacterBody2D

	state_machine.update(delta)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	state_machine.physics_update(delta)

func _draw() -> void:
	var region: Rect2 = _get_current_frame_region()
	var dest: Rect2 = Rect2(-36, -86, 72, 112)
	if visual_state == "dead":
		dest = Rect2(-54, -40, 108, 48)
	elif visual_state == "attack_special":
		dest = Rect2(-52, -104, 104, 120)
	elif visual_state == "jump":
		dest = Rect2(-36, -88, 72, 112)

	if facing < 0:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1, 1))

	var modulate_color: Color = Color(0.78, 0.82, 1.0, 1.0)
	if invuln_time > 0.0:
		modulate_color = Color(1.0, 0.95, 0.65, 1.0)

	draw_texture_rect_region(SHEET, dest, region, modulate_color)

	if facing < 0:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _get_current_frame_region() -> Rect2:
	var tick: int = Time.get_ticks_msec()
	match visual_state:
		"idle":
			return FRAME_IDLE_A if int(tick / 350) % 2 == 0 else FRAME_IDLE_B
		"move":
			return FRAME_MOVE_A if int(tick / 130) % 2 == 0 else FRAME_MOVE_B
		"attack_fast":
			return FRAME_ATTACK_FAST
		"attack_strong":
			return FRAME_ATTACK_STRONG
		"attack_special":
			return FRAME_ATTACK_SPECIAL
		"hit":
			return FRAME_HIT
		"dead":
			return FRAME_DEAD
		"jump":
			return FRAME_JUMP
		_:
			return FRAME_IDLE_A

func distance_to_player() -> float:
	if player_ref == null:
		return INF
	return global_position.distance_to(player_ref.global_position)

func horizontal_distance_to_player() -> float:
	if player_ref == null:
		return INF
	return abs(player_ref.global_position.x - global_position.x)

func direction_to_player() -> float:
	if player_ref == null:
		return 0.0
	return sign(player_ref.global_position.x - global_position.x)

func face_player() -> void:
	var dir: float = direction_to_player()
	if dir == 0.0:
		return
	facing = 1 if dir > 0.0 else -1
	queue_redraw()

func set_visual_state(new_state: String) -> void:
	if visual_state == new_state:
		return
	visual_state = new_state
	queue_redraw()

func take_damage(amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	if is_dead or invuln_time > 0.0:
		return

	health = max(health - amount, 0)
	emit_signal("health_changed", health, max_health)

	if knockback != Vector2.ZERO:
		velocity.x = knockback.x

	if health <= 0:
		state_machine.change_state("dead")
	else:
		state_machine.change_state("hit")

func prepare_random_attack() -> void:
	var attack_id: int = randi_range(1, 3)

	match attack_id:
		1:
			current_attack_name = "attack_fast"
			current_attack_damage = 8
			current_attack_duration = 0.45
		2:
			current_attack_name = "attack_strong"
			current_attack_damage = 14
			current_attack_duration = 0.62
		3:
			current_attack_name = "attack_special"
			current_attack_damage = 20
			current_attack_duration = 0.82

	current_attack_knockback = Vector2(260.0 * float(facing), -35.0)
	set_visual_state(current_attack_name)

func apply_attack_if_possible() -> void:
	if player_ref == null or is_dead:
		return

	if horizontal_distance_to_player() <= attack_range + 8.0:
		if player_ref.has_method("take_damage"):
			player_ref.take_damage(current_attack_damage, current_attack_knockback)

func try_jump() -> void:
	if is_on_floor() and jump_cooldown <= 0.0 and not is_dead:
		velocity.y = jump_velocity
		set_visual_state("jump")
		jump_cooldown = randf_range(jump_interval_min, jump_interval_max)

func on_chase_state_started() -> void:
	control_locked = false
	if not is_on_floor():
		set_visual_state("jump")
	else:
		set_visual_state("move")

func on_hit_state_started() -> void:
	control_locked = true
	invuln_time = 0.28
	set_visual_state("hit")

func on_cooldown_state_started() -> void:
	control_locked = true
	set_visual_state("idle")

func on_dead_state_started() -> void:
	control_locked = true
	is_dead = true
	velocity = Vector2.ZERO
	set_visual_state("dead")
	emit_signal("died")
