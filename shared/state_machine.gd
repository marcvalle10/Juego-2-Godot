extends Node
class_name StateMachine

@export var initial_state: String = "Idle"

var actor: CharacterBody2D = null
var current_state: FSMState = null
var states: Dictionary = {}

func init(p_actor: CharacterBody2D) -> void:
	actor = p_actor
	states.clear()

	for child in get_children():
		if child is FSMState:
			var state: FSMState = child
			state.actor = actor
			state.state_machine = self
			states[state.name.to_lower()] = state

	if not states.is_empty():
		change_state(initial_state.to_lower())

func change_state(new_state_name: String, msg: Dictionary = {}) -> void:
	var key: String = new_state_name.to_lower()
	if not states.has(key):
		push_warning("Estado no encontrado: %s" % new_state_name)
		return

	if current_state != null:
		current_state.exit()

	current_state = states[key] as FSMState
	current_state.enter(msg)

func update(delta: float) -> void:
	if current_state != null:
		current_state.update(delta)

func physics_update(delta: float) -> void:
	if current_state != null:
		current_state.physics_update(delta)

func get_state_name() -> String:
	return "" if current_state == null else String(current_state.name)
