extends Node3D

@onready var doorOneAnimation : AnimationPlayer = $doors/door1
@onready var doorTwoAnimation : AnimationPlayer = $doors/door2
@onready var doorDetectOne : Area3D = $doors/detectEnemiesDoor1
@onready var doorDetectTwo : Area3D = $doors/detectEnemiesDoor2
@onready var getEnemies : Node = $enemies
@onready var spawners := $enemies/Node.get_children()
@onready var enemy := load("res://scenes/enemy_test.tscn")

var doorOneOpen := false
var doorTwoOpen := false
var activeEnemies : int = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	#door opening
	if doorDetectOne.get_overlapping_bodies().size() >= 1 and !doorOneOpen:
		doorOneAnimation.play("door open")
		doorOneOpen = true
	elif doorDetectOne.get_overlapping_bodies().size() == 0 and doorOneOpen:
		doorOneAnimation.play_backwards("door open")
		doorOneOpen = false
	
	if doorDetectTwo.get_overlapping_bodies().size() >= 1 and !doorTwoOpen:
		doorTwoAnimation.play("door open")
		doorTwoOpen = true
	elif doorDetectTwo.get_overlapping_bodies().size() == 0 and doorTwoOpen:
		doorTwoAnimation.play_backwards("door open")
		doorTwoOpen = true


func spawnEnemy():
	var currnetEnemy : enemyGrounded = enemy.instantiate()
	var spawnPoint := randi_range(0, spawners.size())
	currnetEnemy.attack = randi_range(-10, -30)
	currnetEnemy.enemyType = randi_range(0, currnetEnemy.type.size())
	
		
