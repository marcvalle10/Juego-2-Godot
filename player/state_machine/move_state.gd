extends FSMState

func enter(_msg: Dictionary = {}) -> void:
	actor.on_move_state_started()

func update(_delta: float) -> void:
	if actor.consume_attack_request():
		state_machine.change_state("attack")
		return

	if abs(actor.get_move_input()) == 0.0 and actor.is_on_floor():
		state_machine.change_state("idle")

func physics_update(_delta: float) -> void:
	if actor.consume_jump_request():
		actor.try_jump()

	var direction: float = actor.get_move_input()
	if direction == 0.0:
		actor.velocity.x = move_toward(actor.velocity.x, 0.0, actor.speed)
	else:
		actor.set_facing_from_direction(direction)
		actor.velocity.x = direction * actor.speed

	if not actor.is_on_floor():
		actor.set_visual_state("jump")
	else:
		actor.set_visual_state("move")

	actor.move_and_slide()
	actor.queue_redraw()
