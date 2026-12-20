extends CharacterBody3D
class_name enemyGrounded

const ACCEL := 6.0

@onready var nav := $NavigationAgent3D
@onready var mesh := $CollisionShape3D/MeshInstance3D
@onready var shootTimer := $shootTimer
@onready var bullet := preload("res://scenes/bullet.tscn")
@onready var activeBullets := $activeBullets
@onready var healthBar := %healthBar
@onready var playerDetector := %playerDetect
@onready var enemyDetector := %checkEnemies
@onready var disToPlayer := $distanceToPlayer
@onready var healthPickup := preload("res://scenes/enemyStuff/health_pickup.tscn")

@export var speed := 4.0
@export var health := 100
@export var player : player
@export var enemyType := type.WEAK
@export var currentState := enemyState.IDLE
@export var allowedDisToPlayer := 6.0
@export var attack := -10
@export var playerDetected := false

var getParentNode

enum enemyState {
	IDLE,
	PATROLING,
	ATTACKING
}

enum type {
	WEAK,
	STRONG
}


func _ready() -> void:
	getParentNode = get_parent().get_parent()
	player = getParentNode.get_node("player")
	disToPlayer.global_rotation.y = 0
	nav.target_desired_distance = allowedDisToPlayer
	shootTimer.wait_time = randf_range(1.4, 2)
	


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	healthBar.look_at(player.position)
	#disToPlayer.get_child(0).position = player.global_position + Vector3(1, 0, 0)
	
	if health <= 90:
		healthBar.frame = 1
	if health <= 80:
		healthBar.frame = 2
	if health <= 70:
		healthBar.frame = 3
	if health <= 60:
		healthBar.frame = 4
	if health <= 50:
		healthBar.frame = 5
	if health <= 40:
		healthBar.frame = 6
	if health <= 30:
		healthBar.frame = 7
	if health <= 20:
		healthBar.frame = 8
	if health <= 10:
		healthBar.frame = 9
	if health == 0:
		healthBar.frame = 10
	
	disToPlayer.target_position = player.global_position - global_position
	
		
	
	if playerDetected or health < 100:
		currentState = enemyState.ATTACKING
		playerDetected = true
		
		var getBodies : Array = enemyDetector.get_overlapping_bodies()
		for i in getBodies.size():
			getBodies[i].playerDetected = true
	else:
		currentState = enemyState.IDLE
	
	match currentState:
		enemyState.IDLE:
			pass
		enemyState.ATTACKING:
			playerDetector.look_at(player.position)
			#I have used this tutorial to figure out how to move the enemy to the players position
			#https://www.youtube.com/watch?v=XvRY-g27OQk
			var direction = (nav.get_next_path_position() - global_position).normalized()
			if !nav.is_navigation_finished():
				velocity.x = speed * direction.x
				velocity.z = speed * direction.z
			else:
				velocity.x = 0
				velocity.z = 0
			#print(nav.get_next_path_position())
			nav.target_position = player.position
			if disToPlayer.get_collider() == player:
				if shootTimer.is_stopped():
					shootTimer.start()
		
	move_and_slide()
	
	if health <= 0:
		if randf() >= 0.8:
			var add = healthPickup.instantiate()
			getParentNode.add_child(add)
			add.position = position + Vector3(0, 0.15, 0)
			
		queue_free()
	


func _on_player_detect_body_entered(body: Node3D) -> void:
	if disToPlayer.get_collider() != null:
		if body.get("name") == "player" and disToPlayer.get_collider() == player:
			playerDetected = true


func _on_shoot_timer_timeout() -> void:
	var currentBullet : bullets = bullet.instantiate()
	activeBullets.add_child(currentBullet)
	currentBullet.player = player
	currentBullet.shootDirection(player.position)
	currentBullet.damage = attack


func changeHealth(damage : int):
	match enemyType:
		type.WEAK:
			health += damage * 4
		type.STRONG:
			health += damage
