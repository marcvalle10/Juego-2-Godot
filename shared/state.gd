extends Node
class_name FSMState

var actor: CharacterBody2D = null
var state_machine: StateMachine = null

func enter(_msg: Dictionary = {}) -> void:
	pass

func exit() -> void:
	pass

func update(_delta: float) -> void:
	pass

func physics_update(_delta: float) -> void:
	pass
