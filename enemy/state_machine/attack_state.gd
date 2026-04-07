extends FSMState

var timer: float = 0.0
var hit_done: bool = false

func enter(_msg: Dictionary = {}) -> void:
	actor.face_player()
	actor.prepare_random_attack()
	timer = actor.current_attack_duration
	hit_done = false
	actor.velocity.x = 0.0
	actor.control_locked = true

func update(delta: float) -> void:
	timer -= delta

	if not hit_done and timer <= actor.current_attack_duration * 0.45:
		hit_done = true
		actor.apply_attack_if_possible()

	if timer <= 0.0:
		state_machine.change_state("cooldown")

func physics_update(_delta: float) -> void:
	actor.velocity.x = 0.0
	actor.move_and_slide()
