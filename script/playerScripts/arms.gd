extends Node3D

class_name arms

@onready var weaponMeshes := $weaponMeshes.get_children()
@onready var stateMachine = $AnimationTree
@onready var subCam := %weaponCam

@export var currentWeapon : int
@export var currentState := state.IDLE

enum state {
	IDLE,
	FIRE,
	RELOAD,
	WEAPONCHANGE
}


func _process(_delta: float) -> void:
	print(stateMachine["parameters/conditions/fire"])


func changeAnimation(changeToState):
	currentState = changeToState
	match currentState:
		state.IDLE:
			stateMachine["parameters/conditions/idle"] = true
			stateMachine["parameters/conditions/fire"] = false
		state.FIRE:
			stateMachine["parameters/conditions/idle"] = false
			stateMachine["parameters/conditions/fire"] = true
	
