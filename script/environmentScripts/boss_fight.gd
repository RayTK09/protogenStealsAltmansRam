extends Node3D

@onready var doorOneAnimation : AnimationPlayer = $doors/door1
@onready var doorTwoAnimation : AnimationPlayer = $doors/door2
@onready var doorDetectOne : Area3D = $doors/detectEnemiesDoor1
@onready var doorDetectTwo : Area3D = $doors/detectEnemiesDoor2
@onready var getEnemies : Node = $enemies
@onready var spawners := $spawnerNode.get_children()
@onready var enemy := load("res://scenes/enemyStuff/enemy_test.tscn")

@export var allowedEnemies : int = 12
@export var disableEnemies := false

var doorOneOpen := false
var doorTwoOpen := false
var activeEnemies : int = 0
var wave : int = 1
var spawnWave := false


func _ready() -> void:
	activeEnemies = getEnemies.get_children().size()
	if disableEnemies:
		getEnemies.queue_free()
		$checkActiveEnemies.stop()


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
		doorTwoOpen = false
	
	#waves
	if activeEnemies < allowedEnemies and spawnWave:
		spawnEnemy()
	if activeEnemies == 0:
		spawnWave = true
		wave += 1
	if activeEnemies == allowedEnemies:
		spawnWave = false
	
	if get_node("ram altman") == null and getEnemies != null:
		getEnemies.queue_free()
		$checkActiveEnemies.stop()
		await get_tree().create_timer(3).timeout
		get_tree().change_scene_to_file("res://scenes/levels/win_screen.tscn")


func spawnEnemy():
	var currnetEnemy : enemyGrounded = enemy.instantiate()
	var spawnPoint := randi_range(0, spawners.size() - 1)
	currnetEnemy.attack = randi_range(-10, -30)
	currnetEnemy.enemyType = randi_range(0, currnetEnemy.type.size() - 1)
	currnetEnemy.speed = randi_range(6, 8)
	getEnemies.add_child(currnetEnemy)
	currnetEnemy.position = spawners[spawnPoint].global_position
	currnetEnemy.playerDetected = true
	activeEnemies = getEnemies.get_children().size()


func _on_check_active_enemies_timeout() -> void:
	activeEnemies = getEnemies.get_children().size()
