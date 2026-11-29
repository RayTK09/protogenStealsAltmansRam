extends Node3D

class_name weapons

@onready var global : globals = get_node("/root/Gobals")
@onready var weaponRange := $RayCast3D
@onready var melee := $Area3D
@onready var timer := $Timer
@onready var reloadTimer := $reloadTimer
@onready var scrollTimeout := $scrollTimer

@export var weaponName := "Pistol"
@export var currentWeapon := weapon.PISTOL
@export var ammo := 17
@export var range := 10
@export var damage := 10
@export var timeBetweenShots := 0.1
@export var reloadTime := 2


enum weapon {
	PISTOL,
	ASSULT_RIFLE,
	SMG,
	SHOTGUN,
	ROCKET_LAUNCHER
}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	weaponRange.target_position = Vector3(0, 0, -range)
	timer.wait_time = timeBetweenShots


func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("fire") and timer.is_stopped():
		if weaponRange.get_collider() == null:
			pass
		else:
			weaponRange.get_collider().health -= damage
			print(weaponRange.get_collider().health)
			timer.start()


func _process(delta: float) -> void:
	if Input.is_action_pressed("fire") and timer.is_stopped():
		if weaponRange.get_collider() == null:
			pass
		else:
			if currentWeapon == weapon.ASSULT_RIFLE or currentWeapon == weapon.SMG:
				weaponRange.get_collider().health -= damage
				print(weaponRange.get_collider().health)
				timer.start()
	print(currentWeapon)


func changeWeapon(changeToWeapon : int):
	currentWeapon += changeToWeapon
	if currentWeapon == 5:
		checkHasWeapon(changeToWeapon)
	if currentWeapon > len(weapon):
		currentWeapon = len(weapon)
	elif currentWeapon < 0:
		currentWeapon = 0
	match currentWeapon:
		weapon.PISTOL:
			damage = 10
			weaponName = "Pistol"
		weapon.ASSULT_RIFLE:
			if global.rifle:
				damage = 20
				weaponName = "Assult Rifle"
			else:
				currentWeapon += changeToWeapon
				changeWeapon(changeToWeapon)
		weapon.SMG:
			if global.smg:
				damage = 15
				weaponName = "SMG"
			else:
				currentWeapon += changeToWeapon
				changeWeapon(changeToWeapon)
		weapon.SHOTGUN:
			if global.shotgun:
				damage = 25
				weaponName = "Shotgun"
			else:
				currentWeapon += changeToWeapon
				changeWeapon(changeToWeapon)
		weapon.ROCKET_LAUNCHER:
			if global.rpg:
				damage = 120
				weaponName = "RPG"
			else:
				currentWeapon += changeToWeapon
				changeWeapon(changeToWeapon)


func checkHasWeapon(changeToWeapon : int):
	var topWeapon := [global.rpg, global.shotgun, global.smg, global.rifle, global.pistol]
	for i in topWeapon.size():
		if topWeapon[i] == true:
			currentWeapon = abs(i - 4)
			return
