extends CharacterBody3D

const BULLETDMG : int = -10
const RAMDMG : int = -80

@onready var bullet := preload("res://scenes/bullet.tscn")
@onready var getBullets := $activeBullets
@onready var shootTimer := $Timer
@onready var healthBar := $healthBar/red
@onready var canSeePlayer := $RayCast3D
@onready var movePoints := get_parent().get_node("altmanPoints")

@export var currentAttack := attacks.IDLE
@export var bossHealth : int = 5000

var currentHealth : int
var getPlayer
var playerDamage = BULLETDMG


enum attacks {
	IDLE,
	BULLETS,
	EXPLODE
}


func _ready() -> void:
	getPlayer = get_parent().get_node("player")
	currentHealth = bossHealth


func _process(_delta: float) -> void:
	
	$MeshInstance3D.look_at(getPlayer.global_position)
	
	if currentAttack == attacks.IDLE:
		pass
	else:
		if shootTimer.is_stopped():
			shootTimer.start()
	
	canSeePlayer.target_position = getPlayer.global_position - position
	
	if canSeePlayer.get_collider() != getPlayer and currentAttack != attacks.EXPLODE:
		checkPlayerPointDistances()
	
	healthBar.scale.x = float(currentHealth) / bossHealth


func changeHealth(damage : int):
	currentHealth += damage


func bulletBarrage():
	#no seriously. WTF. what was the issue?????
	var newBullet : bullets = bullet.instantiate()
	get_parent().add_child(newBullet)
	newBullet.position = global_position
	newBullet.damage = playerDamage
	newBullet.player = getPlayer
	newBullet.shootDirection(getPlayer.position + Vector3(randf(), randf(), randf()))


func explosiveRam():
	var newBullet : bullets = bullet.instantiate()
	newBullet.bulletType = newBullet.type.RAM
	get_parent().add_child(newBullet)
	newBullet.position = Vector3(randi_range(-20, 20), 35, randi_range(-20, 20))
	newBullet.damage = playerDamage
	newBullet.player = getPlayer
	


func checkPlayerPointDistances():
	var points : Array = movePoints.get_children()
	for i in points.size():
		if points[i].playerDistance < 25:
			position = points[i].global_position


func _on_timer_timeout() -> void:
	match currentAttack:
		attacks.BULLETS:
			playerDamage = BULLETDMG
			bulletBarrage()
			bulletBarrage()
			bulletBarrage()
			bulletBarrage()
			bulletBarrage()
		attacks.EXPLODE:
			playerDamage = RAMDMG
			explosiveRam()
