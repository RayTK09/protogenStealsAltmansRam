extends Node3D

class_name weapons

const PISTOL_AMMO := 17
const RIFLE_AMMO := 30
const SMG_AMMO := 45
const SHOTGUN_AMMO := 12
const RPG_AMMO := 1

const PISTOL_DMG := 5
const RIFLE_DMG := 20
const SMG_DMG := 7
const SHOTGUN_DMG := 80
const RPG_DMG := 100

const DEFAULT_TTF := 0.2
const SHOTGUN_TTF := 0.8
const SMG_TTF := 0.1

const DEFAULT_RELOAD_TIME := 1.5
const RPG_RELOAD_TIME := 5.0

@onready var global : globals = get_node("/root/Gobals")
@onready var weaponRange := $RayCast3D
@onready var timer := $Timer
@onready var reloadTimer : Timer = $reloadTimer
@onready var scrollTimeout := $scrollTimer
@onready var mesh : arms = $arms
@onready var shotgunPellets := $shotgunPellets
@onready var shotgunTracers := $shotgunTracers
#sfx
@onready var audioPlayer := $AudioStreamPlayer
@onready var pistolSFX := load("res://assets/sounds/9mm Single.mp3")
@onready var rifleSFX := load("res://assets/sounds/556 Single MP3.mp3")
@onready var shotgunSFX := load("res://assets/sounds/20 Gauge Single.mp3")
@onready var rpgSFX := load("res://assets/sounds/rpg7Fire.mp3")

@export var weaponName := "Pistol"
@export var currentWeapon := weapon.PISTOL
@export var ammo := 17
@export var damage := PISTOL_DMG
@export var reloadTime := 2.0
@export var shotgunSpread := 36
@export var timeToShoot := 0.2
@export var disableFire := false

var currentPistolAmmo := PISTOL_AMMO
var currentRifleAmmo := RIFLE_AMMO
var currentSmgAmmo := SMG_AMMO
var currentShotgunAmmo := SHOTGUN_AMMO
var currentRpgAmmo := RPG_AMMO

enum weapon {
	PISTOL,
	ASSULT_RIFLE,
	SMG,
	SHOTGUN,
	ROCKET_LAUNCHER
}


func _input(_event: InputEvent) -> void:
	if currentWeapon != weapon.ASSULT_RIFLE or currentWeapon != weapon.SMG:
		if Input.is_action_just_pressed("fire") and timer.is_stopped() and reloadTimer.is_stopped() and !disableFire:
			ammo -= 1
			if currentWeapon == weapon.SHOTGUN:
				audioPlayer.pitch_scale = randf_range(0.90, 1.1)
				audioPlayer.stream = shotgunSFX
				var getPellets := shotgunPellets.get_children()
				var getTracers := shotgunTracers.get_children()
				for i in getPellets.size():
					getPellets[i].rotation = Vector3(randf_range(-PI / shotgunSpread, PI / shotgunSpread),randf_range(-PI / shotgunSpread, PI / shotgunSpread), 0)
					getTracers[i].look_at(getPellets[i].get_child(0).global_position)
					
				shotgunTracers.show()
				await get_tree().create_timer(0.05).timeout
				shotgunTracers.hide()
			elif currentWeapon == weapon.ROCKET_LAUNCHER:
				audioPlayer.pitch_scale = randf_range(0.90, 1.1)
				audioPlayer.stream = rpgSFX
			else:
				audioPlayer.pitch_scale = randf_range(0.90, 1.1)
				audioPlayer.stream = pistolSFX
				%bulletTracer.show()
				await get_tree().create_timer(0.05).timeout
				%bulletTracer.hide()
			if weaponRange.get_collider() == null:
				pass
			else:
				if currentWeapon == weapon.ROCKET_LAUNCHER:
					pass
				elif currentWeapon == weapon.SHOTGUN:
					var getPellets := shotgunPellets.get_children()
					for i in getPellets.size():
						if getPellets[i].get_collider() != null:
							getPellets[i].get_collider().changeHealth(-damage / getPellets.size())
						#print(getPellets[i].rotation)
				else:
					weaponRange.get_collider().changeHealth(-damage)
			
			timer.start()
			audioPlayer.play()
			mesh.changeAnimation(mesh.state.FIRE)
			await timer.timeout
			mesh.changeAnimation(mesh.state.IDLE)


func _physics_process(_delta: float) -> void:
	if currentWeapon == weapon.ASSULT_RIFLE or currentWeapon == weapon.SMG:
		if Input.is_action_pressed("fire") and timer.is_stopped() and reloadTimer.is_stopped() and !disableFire:
			audioPlayer.stream = rifleSFX
			audioPlayer.pitch_scale = randf_range(0.95, 1.05)
			ammo -= 1
			if weaponRange.get_collider() == null:
				pass
			else:
				weaponRange.get_collider().changeHealth(-damage)
			mesh.changeAnimation(mesh.state.FIRE)
			timer.start()
			%bulletTracer.show()
			await get_tree().create_timer(0.01).timeout
			%bulletTracer.hide()
			audioPlayer.play()
		elif Input.is_action_just_released("fire"):
			mesh.changeAnimation(mesh.state.IDLE)
		
	#print(ammo)
	
	if ammo <= 0 and reloadTimer.is_stopped() or Input.is_action_just_pressed("reload") and reloadTimer.is_stopped():
		if currentWeapon == weapon.ROCKET_LAUNCHER:
			reloadTime = RPG_RELOAD_TIME
		else:
			reloadTime = DEFAULT_RELOAD_TIME
			
		reloadTimer.wait_time = reloadTime
		reloadTimer.start()
		
	
	if !reloadTimer.is_stopped():
		mesh.reload(reloadTime)
	


func changeWeapon(changeToWeapon : int, usingNumbers : bool):
	reloadTimer.stop()
	mesh.reset(currentWeapon)
	#save current ammo
	match currentWeapon:
		weapon.PISTOL:
			currentPistolAmmo = ammo
		weapon.ASSULT_RIFLE:
			currentRifleAmmo = ammo
		weapon.SMG:
			currentSmgAmmo = ammo
		weapon.SHOTGUN:
			currentShotgunAmmo = ammo
		weapon.ROCKET_LAUNCHER:
			currentRpgAmmo = ammo
	
	#change to the weapon by its position in the enum
	if usingNumbers:
		var lastWeapon = currentWeapon
		currentWeapon = changeToWeapon
		match currentWeapon:
			weapon.PISTOL:
				damage = 10
				weaponName = "Pistol"
				ammo = currentPistolAmmo
			weapon.ASSULT_RIFLE:
				if global.rifle:
					damage = 20
					weaponName = "Assult Rifle"
					ammo = currentRifleAmmo
				else:
					currentWeapon = lastWeapon
			weapon.SMG:
				if global.smg:
					damage = 15
					weaponName = "SMG"
					ammo = currentSmgAmmo
				else:
					currentWeapon = lastWeapon
			weapon.SHOTGUN:
				if global.shotgun:
					damage = 25
					weaponName = "Shotgun"
					ammo = currentShotgunAmmo
				else:
					currentWeapon = lastWeapon
			weapon.ROCKET_LAUNCHER:
				if global.rpg:
					damage = 120
					weaponName = "RPG"
					ammo = currentRpgAmmo
				else:
					currentWeapon = lastWeapon
	#change with scrollwheel
	else:
		currentWeapon += changeToWeapon
		if currentWeapon > len(weapon):
			currentWeapon = len(weapon)
		elif currentWeapon < 0:
			currentWeapon = 0
	
		match currentWeapon:
			weapon.PISTOL:
				damage = PISTOL_DMG
				weaponName = "Pistol"
				ammo = currentPistolAmmo
				timer.wait_time = DEFAULT_TTF
			weapon.ASSULT_RIFLE:
				if global.rifle:
					damage = RIFLE_DMG
					weaponName = "Assult Rifle"
					ammo = currentRifleAmmo
					timer.wait_time = DEFAULT_TTF
				else:
					changeWeapon(changeToWeapon, false)
			weapon.SMG:
				if global.smg:
					damage = SMG_DMG
					weaponName = "SMG"
					ammo = currentSmgAmmo
					timer.wait_time = SMG_TTF
				else:
					changeWeapon(changeToWeapon, false)
			weapon.SHOTGUN:
				if global.shotgun:
					damage = SHOTGUN_DMG
					weaponName = "Shotgun"
					ammo = currentShotgunAmmo
					timer.wait_time = SHOTGUN_TTF
				else:
					changeWeapon(changeToWeapon, false)
			weapon.ROCKET_LAUNCHER:
				if global.rpg:
					damage = RPG_DMG
					weaponName = "RPG"
					ammo = currentRpgAmmo
					timer.wait_time = DEFAULT_TTF
				else:
					changeWeapon(changeToWeapon, false)
		if currentWeapon == 5:
			checkHasWeapon()
	mesh.currentWeapon = currentWeapon
	mesh.changeWeapon()
	mesh.changeAnimation(mesh.state.IDLE)
	print(currentWeapon)


func checkHasWeapon():
	var topWeapon := [global.rpg, global.shotgun, global.smg, global.rifle, global.pistol]
	for i in topWeapon.size():
		if topWeapon[i] == true:
			changeWeapon(abs(i - 4), true)
			mesh.changeAnimation(mesh.state.IDLE)
			return


func _on_reload_timer_timeout() -> void:
	match currentWeapon:
		weapon.PISTOL:
			ammo = PISTOL_AMMO
		weapon.ASSULT_RIFLE:
			ammo = RIFLE_AMMO
		weapon.SMG:
			ammo = SMG_AMMO
		weapon.SHOTGUN:
			ammo = SHOTGUN_AMMO
		weapon.ROCKET_LAUNCHER:
			ammo = RPG_AMMO
