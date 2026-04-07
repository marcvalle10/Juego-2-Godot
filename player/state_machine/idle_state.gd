extends FSMState

func enter(_msg := {}) -> void:
    actor.on_idle_state_started()
    actor.velocity.x = 0.0

func update(_delta: float) -> void:
    if actor.consume_attack_request():
        state_machine.change_state("attack")
        return

    if abs(actor.get_move_input()) > 0.0:
        state_machine.change_state("move")

func physics_update(_delta: float) -> void:
    if actor.consume_jump_request():
        actor.try_jump()
    actor.move_and_slide()
