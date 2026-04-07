extends FSMState

var timer: float = 0.0

func enter(_msg := {}) -> void:
    timer = randf_range(actor.cooldown_min, actor.cooldown_max)
    actor.on_cooldown_state_started()
    actor.velocity.x = 0.0

func update(delta: float) -> void:
    timer -= delta
    if timer <= 0.0:
        state_machine.change_state("chase")

func physics_update(_delta: float) -> void:
    actor.velocity.x = 0.0
    actor.move_and_slide()
