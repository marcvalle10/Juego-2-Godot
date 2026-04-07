extends FSMState

func enter(_msg := {}) -> void:
    actor.on_dead_state_started()

func physics_update(_delta: float) -> void:
    actor.velocity = Vector2.ZERO
    actor.move_and_slide()
