extends FSMState

var timer: float = 0.0
var hit_done: bool = false

func enter(_msg := {}) -> void:
    timer = 0.34
    hit_done = false
    actor.on_attack_state_started()
    actor.velocity.x = 0.0

func update(delta: float) -> void:
    timer -= delta

    if not hit_done and timer <= 0.18:
        hit_done = true
        actor.deal_damage_to_enemies()

    if timer <= 0.0:
        state_machine.change_state("idle")

func physics_update(_delta: float) -> void:
    actor.velocity.x = 0.0
    actor.move_and_slide()

func exit() -> void:
    actor.control_locked = false
