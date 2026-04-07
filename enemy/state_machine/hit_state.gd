extends FSMState

var timer: float = 0.0

func enter(_msg := {}) -> void:
    timer = 0.28
    actor.on_hit_state_started()

func update(delta: float) -> void:
    timer -= delta
    if timer <= 0.0:
        state_machine.change_state("chase")

func physics_update(_delta: float) -> void:
    actor.velocity.x = move_toward(actor.velocity.x, 0.0, 55.0)
    actor.move_and_slide()

func exit() -> void:
    if not actor.is_dead:
        actor.control_locked = false
