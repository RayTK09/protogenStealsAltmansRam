extends Node3D

@onready var weaponMeshes := $weaponMeshes.get_children()
@onready var aniTree := $AnimationTree
@onready var subCam := %weaponCam

@export var currentWeapon : int
@export var reloading := false
@export var isFiring := false

var stateMachine



func _ready() -> void:
	stateMachine = aniTree.get("parameters/playback")
	stateMachine.travel("takeoutPistol")


func _process(delta: float) -> void:
	changeAnimation()


func changeAnimation():
	if reloading:
		stateMachine.travel("")
	
	if isFiring:
		 
	
