extends Node3D

class_name arms

@onready var mesh := $Armature/Skeleton3D/weaponMeshes
@onready var weaponMeshes := $Armature/Skeleton3D/weaponMeshes.get_children()
@onready var stateMachine = $AnimationTree
@onready var subCam := %weaponCam
@onready var rocket := $Armature/Skeleton3D/weaponMeshes/launcher/rocket
@onready var reloadTimer := $reload

@export var currentWeapon : int
@export var currentState := state.IDLE

var isResetting := false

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
					stateMachine["parameters/conditions/pistolEquip"] = true
					stateMachine["parameters/conditions/rifleEquip"] = false
					stateMachine["parameters/conditions/shotgunEquip"] = false
					stateMachine["parameters/pistol/conditions/fire"] = false
					stateMachine["parameters/pistol/conditions/idle"] = true
				weapon.RIFLE:
					stateMachine["parameters/conditions/pistolEquip"] = false
					stateMachine["parameters/conditions/rifleEquip"] = true
					stateMachine["parameters/conditions/shotgunEquip"] = false
					stateMachine["parameters/rifle/conditions/fire"] = false
					stateMachine["parameters/rifle/conditions/idle"] = true
				weapon.SMG:
					stateMachine["parameters/conditions/pistolEquip"] = false
					stateMachine["parameters/conditions/rifleEquip"] = true
					stateMachine["parameters/conditions/shotgunEquip"] = false
					stateMachine["parameters/rifle/conditions/smgFire"] = false
					stateMachine["parameters/rifle/conditions/idle"] = true
				weapon.SHOTGUN:
					stateMachine["parameters/conditions/pistolEquip"] = false
					stateMachine["parameters/conditions/rifleEquip"] = false
					stateMachine["parameters/conditions/shotgunEquip"] = true
					stateMachine["parameters/shotgun/conditions/fire"] = false
					stateMachine["parameters/shotgun/conditions/idle"] = true
				weapon.RPG:
					stateMachine["parameters/conditions/pistolEquip"] = true
					stateMachine["parameters/conditions/rifleEquip"] = false
					stateMachine["parameters/conditions/shotgunEquip"] = false
					stateMachine["parameters/pistol/conditions/fire"] = false
					stateMachine["parameters/pistol/conditions/idle"] = true
		state.FIRE:
			match currentWeapon:
				weapon.PISTOL:
					stateMachine["parameters/pistol/conditions/fire"] = true
					stateMachine["parameters/pistol/conditions/idle"] = false
				weapon.RIFLE:
					stateMachine["parameters/rifle/conditions/fire"] = true
					stateMachine["parameters/rifle/conditions/idle"] = false
				weapon.SMG:
					stateMachine["parameters/rifle/conditions/smgFire"] = true
					stateMachine["parameters/rifle/conditions/idle"] = false
				weapon.SHOTGUN:
					stateMachine["parameters/shotgun/conditions/fire"] = true
					stateMachine["parameters/shotgun/conditions/idle"] = false
					
				weapon.RPG:
					stateMachine["parameters/pistol/conditions/fire"] = true
					stateMachine["parameters/pistol/conditions/idle"] = false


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


func reload(reloadTime : float):
	#save the state of the guns
	changeAnimation(state.IDLE)
	var pistol = stateMachine["parameters/conditions/pistolEquip"]
	var rifle = stateMachine["parameters/conditions/rifleEquip"]
	var shotgun = stateMachine["parameters/conditions/shotgunEquip"]
	#change all states to false
	stateMachine["parameters/conditions/pistolEquip"] = false
	stateMachine["parameters/conditions/rifleEquip"] = false
	stateMachine["parameters/conditions/shotgunEquip"] = false
	stateMachine["parameters/pistol/conditions/fire"] = false
	stateMachine["parameters/rifle/conditions/fire"] = false
	stateMachine["parameters/rifle/conditions/smgFire"] = false
	stateMachine["parameters/shotgun/conditions/fire"] = false
	stateMachine["parameters/pistol/conditions/fire"] = false
	#then set reload
	stateMachine["parameters/conditions/reload"] = true
	
	if currentWeapon == weapon.RPG:
		stateMachine["parameters/reload/TimeScale/scale"] = 0.33
	else:
		stateMachine["parameters/reload/TimeScale/scale"] = 1
		
	reloadTimer.wait_time = reloadTime
	reloadTimer.start()
	await reloadTimer.timeout
	stateMachine["parameters/conditions/reload"] = false
	stateMachine["parameters/conditions/pistolEquip"] = pistol
	stateMachine["parameters/conditions/rifleEquip"] = rifle
	stateMachine["parameters/conditions/shotgunEquip"] = shotgun


func reset(gun):
	match gun:
		weapon.PISTOL:
			stateMachine["parameters/conditions/pistolEquip"] = true
			stateMachine["parameters/conditions/rifleEquip"] = false
			stateMachine["parameters/conditions/shotgunEquip"] = false
			stateMachine["parameters/pistol/conditions/fire"] = false
			stateMachine["parameters/pistol/conditions/idle"] = true
		weapon.RIFLE:
			stateMachine["parameters/conditions/pistolEquip"] = false
			stateMachine["parameters/conditions/rifleEquip"] = true
			stateMachine["parameters/conditions/shotgunEquip"] = false
			stateMachine["parameters/rifle/conditions/fire"] = false
			stateMachine["parameters/rifle/conditions/idle"] = true
		weapon.SMG:
			stateMachine["parameters/conditions/pistolEquip"] = false
			stateMachine["parameters/conditions/rifleEquip"] = true
			stateMachine["parameters/conditions/shotgunEquip"] = false
			stateMachine["parameters/rifle/conditions/smgFire"] = false
			stateMachine["parameters/rifle/conditions/idle"] = true
		weapon.SHOTGUN:
			stateMachine["parameters/conditions/pistolEquip"] = false
			stateMachine["parameters/conditions/rifleEquip"] = false
			stateMachine["parameters/conditions/shotgunEquip"] = true
			stateMachine["parameters/shotgun/conditions/fire"] = false
			stateMachine["parameters/shotgun/conditions/idle"] = true
		weapon.RPG:
			stateMachine["parameters/conditions/pistolEquip"] = true
			stateMachine["parameters/conditions/rifleEquip"] = false
			stateMachine["parameters/conditions/shotgunEquip"] = false
			stateMachine["parameters/pistol/conditions/fire"] = false
			stateMachine["parameters/pistol/conditions/idle"] = true
	
	stateMachine["parameters/conditions/reload"] = false
	reloadTimer.stop()
