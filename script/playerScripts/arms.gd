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
			match currentWeapon:
				weapon.PISTOL:
					stateMachine["parameters/conditions/idlePistol"] = true
					stateMachine["parameters/conditions/idleRifle"] = false
					stateMachine["parameters/conditions/fire"] = false
					stateMachine["parameters/conditions/rifleFire"] = false
				weapon.RIFLE:
					stateMachine["parameters/conditions/idlePistol"] = false
					stateMachine["parameters/conditions/idleRifle"] = true
					stateMachine["parameters/conditions/fire"] = false
					stateMachine["parameters/conditions/rifleFire"] = false
				weapon.SMG:
					stateMachine["parameters/conditions/idlePistol"] = false
					stateMachine["parameters/conditions/idleRifle"] = true
					stateMachine["parameters/conditions/fire"] = false
					stateMachine["parameters/conditions/rifleFire"] = false
				weapon.SHOTGUN:
					stateMachine["parameters/conditions/idlePistol"] = false
					stateMachine["parameters/conditions/idleRifle"] = false
					stateMachine["parameters/conditions/fire"] = false
					stateMachine["parameters/conditions/rifleFire"] = false
				weapon.RPG:
					stateMachine["parameters/conditions/idlePistol"] = true
					stateMachine["parameters/conditions/idleRifle"] = false
					stateMachine["parameters/conditions/fire"] = false
					stateMachine["parameters/conditions/rifleFire"] = false
					rocket.position.z = -10
		state.FIRE:
			stateMachine["parameters/conditions/idlePistol"] = false
			stateMachine["parameters/conditions/fire"] = true
			match currentWeapon:
				weapon.PISTOL:
					stateMachine["parameters/conditions/idlePistol"] = false
					stateMachine["parameters/conditions/idleRifle"] = false
					stateMachine["parameters/conditions/fire"] = true
					stateMachine["parameters/conditions/rifleFire"] = false
				weapon.RIFLE:
					stateMachine["parameters/conditions/idlePistol"] = false
					stateMachine["parameters/conditions/idleRifle"] = false
					stateMachine["parameters/conditions/fire"] = false
					stateMachine["parameters/conditions/rifleFire"] = true
				weapon.SMG:
					stateMachine["parameters/conditions/idlePistol"] = false
					stateMachine["parameters/conditions/idleRifle"] = false
					stateMachine["parameters/conditions/fire"] = false
					stateMachine["parameters/conditions/rifleFire"] = true
				weapon.SHOTGUN:
					stateMachine["parameters/conditions/idlePistol"] = false
					stateMachine["parameters/conditions/idleRifle"] = false
					stateMachine["parameters/conditions/fire"] = false
					stateMachine["parameters/conditions/rifleFire"] = false
				weapon.RPG:
					stateMachine["parameters/conditions/idlePistol"] = false
					stateMachine["parameters/conditions/idleRifle"] = false
					stateMachine["parameters/conditions/fire"] = true
					stateMachine["parameters/conditions/rifleFire"] = false
					rocket.position.z = -10


func changeWeapon():
	match currentWeapon:
		weapon.PISTOL:
			weaponMeshes.get(weapon.PISTOL).visible = true
			weaponMeshes.get(weapon.RIFLE).visible = false
			weaponMeshes.get(weapon.SMG).visible = false
			weaponMeshes.get(weapon.SHOTGUN).visible = false
			weaponMeshes.get(weapon.RPG).visible = false
			stateMachine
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
