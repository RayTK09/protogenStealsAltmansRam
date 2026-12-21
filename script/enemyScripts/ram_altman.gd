extends CharacterBody3D

const BULLETDMG : int = -10
const RAMDMG : int = -80

@onready var bullet := preload("res://scenes/bullet.tscn")
@onready var shootTimer := $Timer
@onready var healthBar := $healthBar/red
@onready var canSeePlayer := $RayCast3D
@onready var movePoints := get_parent().get_node("altmanPoints")
@onready var attackTimer := $changeAttack
@onready var attackCooldown := $attackCooldown
@onready var lightColour := $MeshInstance3D/OmniLight3D
@onready var explosion := load("res://scenes/effects/vfx_ground_explosion_01.tscn")


@export var currentAttack := attacks.IDLE
@export var bossHealth : int = 3000

var currentHealth : int
var getPlayer
var playerDamage = BULLETDMG
var newPosition : Vector3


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
	
	if attackTimer.is_stopped() and attackCooldown.is_stopped():
		attackTimer.wait_time = randi_range(15, 20)
		currentAttack = randi_range(1, attacks.size() - 1)
		attackTimer.start()
	
	if currentAttack == attacks.IDLE:
		newPosition = movePoints.get_child(0).global_position
		lightColour.light_color = Color(1.0, 1.0, 1.0, 1.0)
	else:
		if currentAttack == attacks.EXPLODE:
			newPosition = movePoints.get_child(0).global_position
			lightColour.light_color = Color(1.0, 0.0, 0.0, 1.0)
		if shootTimer.is_stopped():
			shootTimer.start()
	
	position = lerp(position, newPosition, 0.05)
	
	canSeePlayer.target_position = getPlayer.global_position - position
	
	if canSeePlayer.get_collider() != getPlayer and currentAttack != attacks.EXPLODE:
		checkPlayerPointDistances()
	
	healthBar.scale.x = float(currentHealth) / bossHealth
	
	if currentHealth <= 0:
		var explode = explosion.instantiate()
		get_parent().add_child(explode)
		explode.position = global_position
		queue_free()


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
		if points[i].playerDistance < 20:
			newPosition = points[i].global_position


func _on_timer_timeout() -> void:
	match currentAttack:
		attacks.BULLETS:
			lightColour.light_color = Color(1.0, 1.0, 0.0, 1.0)
			playerDamage = BULLETDMG
			bulletBarrage()
			bulletBarrage()
			bulletBarrage()
			bulletBarrage()
			bulletBarrage()
		attacks.EXPLODE:
			playerDamage = RAMDMG
			explosiveRam()


func _on_change_attack_timeout() -> void:
	currentAttack = attacks.IDLE
	attackCooldown.start()
