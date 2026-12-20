extends CharacterBody3D

@onready var bullet := load("res://scenes/bullet.tscn")

@export var bossHealth : int = 1000

var getPlayer
var currentAttack

enum attack {
	
}


func _ready() -> void:
	getPlayer = get_parent().get_node("player")


func _physics_process(_delta: float) -> void:
	
	look_at(getPlayer.global_position)
	
	
	move_and_slide()


func changeHealth(damage : int):
	bossHealth += damage


func bulletBarrage():
	var newBullet : bullets = bullet.instantiate()
