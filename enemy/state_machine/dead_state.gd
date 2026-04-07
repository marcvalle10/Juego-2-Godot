extends FSMState

var timer: float = 0.0

func enter(_msg := {}) -> void:
    timer = 1.0
    actor.on_dead_state_started()

func update(delta: float) -> void:
    timer -= delta
    if timer <= 0.0:
        actor.queue_free()

func physics_update(_delta: float) -> void:
    actor.velocity = Vector2.ZERO
    actor.move_and_slide()
