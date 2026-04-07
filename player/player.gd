extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal died

const SHEET: Texture2D = preload("res://assets/sprites/hooded_sheet.png")

const FRAME_IDLE_A: Rect2 = Rect2(18, 22, 43, 76)
const FRAME_IDLE_B: Rect2 = Rect2(105, 25, 42, 73)

const FRAME_MOVE_A: Rect2 = Rect2(18, 368, 43, 75)
const FRAME_MOVE_B: Rect2 = Rect2(102, 373, 48, 67)

# Ataques corregidos para que se parezcan al asset que adjuntaste
const FRAME_ATTACK_FAST: Rect2 = Rect2(188, 706, 56, 80)
const FRAME_ATTACK_STRONG: Rect2 = Rect2(274, 704, 82, 86)
const FRAME_ATTACK_SPECIAL: Rect2 = Rect2(356, 704, 82, 88)

const FRAME_HIT: Rect2 = Rect2(107, 718, 43, 70)
const FRAME_DEAD: Rect2 = Rect2(523, 672, 77, 30)

# Salto corregido: usa frame más coherente con el cuerpo en aire
const FRAME_JUMP: Rect2 = Rect2(102, 544, 44, 72)

@export var speed: float = 240.0
@export var gravity: float = 1600.0
@export var max_health: int = 100
@export var attack_damage: int = 18
@export var knockback_strength: float = 220.0
@export var jump_velocity: float = -560.0

@onready var state_machine: StateMachine = $StateMachine
@onready var hurtbox: Area2D = $Hurtbox
@onready var attack_area: Area2D = $AttackArea

var health: int = 100
var facing: int = 1
var control_locked: bool = false
var is_dead: bool = false
var invuln_time: float = 0.0
var visual_state: String = "idle"
var _attack_requested: bool = false
var _jump_requested: bool = false
var current_attack_visual: String = "attack_fast"

func _ready() -> void:
	add_to_group("player")
	_ensure_input_actions()
	health = max_health
	hurtbox.add_to_group("player_hurtbox")
	state_machine.init(self)
	emit_signal("health_changed", health, max_health)
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		_attack_requested = true
	if event.is_action_pressed("jump"):
		_jump_requested = true

func _process(delta: float) -> void:
	if invuln_time > 0.0:
		invuln_time = max(invuln_time - delta, 0.0)
		queue_redraw()
	state_machine.update(delta)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	state_machine.physics_update(delta)

func _draw() -> void:
	var region: Rect2 = _get_current_frame_region()
	var dest: Rect2 = Rect2(-34, -86, 68, 112)

	match visual_state:
		"dead":
			dest = Rect2(-52, -40, 104, 48)
		"jump":
			dest = Rect2(-34, -82, 68, 104)
		"attack_fast":
			dest = Rect2(-42, -92, 84, 116)
		"attack_strong":
			dest = Rect2(-50, -96, 100, 120)
		"attack_special":
			dest = Rect2(-50, -98, 100, 122)

	if facing < 0:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1, 1))

	var modulate_color: Color = Color.WHITE
	if invuln_time > 0.0:
		modulate_color = Color(1.0, 0.7, 0.7, 1.0)

	draw_texture_rect_region(SHEET, dest, region, modulate_color)

	if facing < 0:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _get_current_frame_region() -> Rect2:
	var tick: int = Time.get_ticks_msec()

	match visual_state:
		"idle":
			return FRAME_IDLE_A if int(tick / 350) % 2 == 0 else FRAME_IDLE_B
		"move":
			return FRAME_MOVE_A if int(tick / 110) % 2 == 0 else FRAME_MOVE_B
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

func get_move_input() -> float:
	if control_locked or is_dead:
		return 0.0
	return Input.get_axis("move_left", "move_right")

func consume_attack_request() -> bool:
	if control_locked or is_dead:
		_attack_requested = false
		return false
	var result: bool = _attack_requested
	_attack_requested = false
	return result

func consume_jump_request() -> bool:
	if control_locked or is_dead:
		_jump_requested = false
		return false
	var result: bool = _jump_requested
	_jump_requested = false
	return result

func try_jump() -> void:
	if is_on_floor() and not control_locked and not is_dead:
		velocity.y = jump_velocity
		set_visual_state("jump")
		queue_redraw()

func set_facing_from_direction(direction: float) -> void:
	if direction == 0.0:
		return
	facing = 1 if direction > 0.0 else -1
	attack_area.position.x = 42.0 * facing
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

func deal_damage_to_enemies() -> void:
	var areas: Array[Area2D] = attack_area.get_overlapping_areas()
	for area in areas:
		var target: Node = area.get_parent()
		if target != null and target.has_method("take_damage"):
			target.take_damage(attack_damage, Vector2(knockback_strength * facing, -40))

func prepare_random_attack_visual() -> void:
	var attack_id: int = randi_range(1, 3)
	match attack_id:
		1:
			current_attack_visual = "attack_fast"
		2:
			current_attack_visual = "attack_strong"
		3:
			current_attack_visual = "attack_special"
	set_visual_state(current_attack_visual)

func on_hit_state_started() -> void:
	control_locked = true
	invuln_time = 0.35
	set_visual_state("hit")

func on_attack_state_started() -> void:
	control_locked = true
	prepare_random_attack_visual()

func on_idle_state_started() -> void:
	control_locked = false
	if is_on_floor():
		set_visual_state("idle")

func on_move_state_started() -> void:
	control_locked = false
	if not is_on_floor():
		set_visual_state("jump")
	else:
		set_visual_state("move")

func on_dead_state_started() -> void:
	is_dead = true
	control_locked = true
	velocity = Vector2.ZERO
	set_visual_state("dead")
	emit_signal("died")

func _ensure_input_actions() -> void:
	_register_action("move_left", [KEY_A, KEY_LEFT])
	_register_action("move_right", [KEY_D, KEY_RIGHT])
	_register_action("attack", [KEY_R])
	_register_action("jump", [KEY_SPACE, KEY_W, KEY_UP])

func _register_action(action_name: String, keys: Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)

	var existing: Array = InputMap.action_get_events(action_name)
	for keycode in keys:
		var found: bool = false
		for event in existing:
			if event is InputEventKey and event.physical_keycode == keycode:
				found = true
				break
		if not found:
			var new_event := InputEventKey.new()
			new_event.physical_keycode = keycode
			InputMap.action_add_event(action_name, new_event)
