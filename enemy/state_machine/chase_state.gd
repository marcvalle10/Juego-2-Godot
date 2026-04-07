extends FSMState

func enter(_msg: Dictionary = {}) -> void:
	actor.on_chase_state_started()

func update(_delta: float) -> void:
	if actor.player_ref == null or actor.is_dead:
		return

	if actor.horizontal_distance_to_player() <= actor.attack_range:
		state_machine.change_state("attack")

func physics_update(_delta: float) -> void:
	if actor.player_ref == null or actor.is_dead:
		actor.velocity.x = 0.0
		actor.move_and_slide()
		return

	var distance: float = actor.horizontal_distance_to_player()
	if distance > actor.chase_range:
		actor.velocity.x = 0.0
		actor.set_visual_state("idle")
	else:
		var direction: float = actor.direction_to_player()
		actor.face_player()
		actor.velocity.x = direction * actor.speed
		actor.try_jump()

	if not actor.is_on_floor():
		actor.set_visual_state("jump")
	elif distance <= actor.chase_range:
		actor.set_visual_state("move")

	actor.move_and_slide()
	actor.queue_redraw()
