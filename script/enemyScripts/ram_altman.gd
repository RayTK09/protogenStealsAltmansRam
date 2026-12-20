extends CharacterBody3D

@onready var bullet := preload("res://scenes/bullet.tscn")
@onready var getBullets := $activeBullets
@onready var shootTimer := $Timer

@export var bossHealth : int = 1000

var getPlayer
var currentAttack
var playerDamage = -5

enum attacks {
	
}


func _ready() -> void:
	getPlayer = get_parent().get_node("player")


func _process(_delta: float) -> void:
	
	$MeshInstance3D.look_at(getPlayer.global_position)
	
	if shootTimer.is_stopped():
		shootTimer.start()
	
	move_and_slide()


func changeHealth(damage : int):
	bossHealth += damage


func bulletBarrage():
	var newBullet : bullets = bullet.instantiate()
	get_parent().add_child(newBullet)
	newBullet.position = global_position
	newBullet.damage = playerDamage
	newBullet.player = getPlayer
	newBullet.shootDirection(getPlayer.position)
	#print(newBullet.linear_velocity)


func _on_timer_timeout() -> void:
	bulletBarrage()
