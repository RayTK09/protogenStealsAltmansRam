extends Node3D

class_name arms

@onready var weaponMeshes := $weaponMeshes.get_children()
@onready var stateMachine = $AnimationTree
@onready var subCam := %weaponCam
@onready var rocket := $weaponMeshes/launcher/rocket

@export var currentWeapon : int
@export var currentState := state.IDLE

enum state {
	IDLE,
	FIRE,
	RELOAD,
	WEAPONCHANGE
}

enum weapon {
	PISTOL,
	RIFLE,
	SMG,
	SHOTGUN,
	RPG
}


func changeAnimation(changeToState):
	currentState = changeToState
	match currentState:
		state.IDLE:
			stateMachine["parameters/conditions/idle"] = true
			stateMachine["parameters/conditions/fire"] = false
		state.FIRE:
			stateMachine["parameters/conditions/idle"] = false
			stateMachine["parameters/conditions/fire"] = true
			match currentWeapon:
				weapon.PISTOL:
					pass
				weapon.RIFLE:
					pass
				weapon.SMG:
					pass
				weapon.SHOTGUN:
					pass
				weapon.RPG:
					rocket.position.z = -10


func changeWeapon():
	match currentWeapon:
		weapon.PISTOL:
			weaponMeshes.get(weapon.PISTOL).visible = true
			weaponMeshes.get(weapon.RIFLE).visible = false
			weaponMeshes.get(weapon.SMG).visible = false
			weaponMeshes.get(weapon.SHOTGUN).visible = false
			weaponMeshes.get(weapon.RPG).visible = false
		weapon.RIFLE:
			weaponMeshes.get(weapon.PISTOL).visible = false
			weaponMeshes.get(weapon.RIFLE).visible = true
			weaponMeshes.get(weapon.SMG).visible = false
			weaponMeshes.get(weapon.SHOTGUN).visible = false
			weaponMeshes.get(weapon.RPG).visible = false
		weapon.SMG:
			weaponMeshes.get(weapon.PISTOL).visible = false
			weaponMeshes.get(weapon.RIFLE).visible = false
			weaponMeshes.get(weapon.SMG).visible = true
			weaponMeshes.get(weapon.SHOTGUN).visible = false
			weaponMeshes.get(weapon.RPG).visible = false
		weapon.SHOTGUN:
			weaponMeshes.get(weapon.PISTOL).visible = false
			weaponMeshes.get(weapon.RIFLE).visible = false
			weaponMeshes.get(weapon.SMG).visible = false
			weaponMeshes.get(weapon.SHOTGUN).visible = true
			weaponMeshes.get(weapon.RPG).visible = false
		weapon.RPG:
			weaponMeshes.get(weapon.PISTOL).visible = false
			weaponMeshes.get(weapon.RIFLE).visible = false
			weaponMeshes.get(weapon.SMG).visible = false
			weaponMeshes.get(weapon.SHOTGUN).visible = false
			weaponMeshes.get(weapon.RPG).visible = true
