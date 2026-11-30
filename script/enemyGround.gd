extends CharacterBody3D

const SPEED := 2.0
const ACCEL := 3.0

@onready var nav := $NavigationAgent3D
@onready var mesh := $CollisionShape3D/MeshInstance3D
@onready var shootTimer := $shootTimer
@onready var bullet := preload("res://scenes/bullet.tscn")
@onready var activeBullets := $activeBullets

@export var player : player
@export var enemyType : String

var health := 100
var playerDetected := false

enum enemyState {
	IDLE,
	PATROLING,
	CAUTION,
	ATTACKING
}


func _ready() -> void:
	var getParentNode = get_parent()
	player = getParentNode.get_child(0)


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	#print(playerDetected)
	if playerDetected:
		mesh.look_at(player.position)
		
		#I have used this tutorial to figure out how to move the enemy to the players position
		#https://www.youtube.com/watch?v=XvRY-g27OQk
		var direction = (nav.get_next_path_position() - global_position).normalized()
		if !nav.is_navigation_finished():
			velocity.x = move_toward(0, SPEED * direction.x, ACCEL)
			velocity.z = move_toward(0, SPEED * direction.z, ACCEL)
		else:
			velocity.x = move_toward(velocity.x, 0, ACCEL)
			velocity.z = move_toward(velocity.z, 0, ACCEL)
		#print(nav.get_next_path_position())
		nav.target_position = player.position
		
	move_and_slide()
	
	if health <= 0:
		queue_free()
	
	if playerDetected and nav.target_reached and shootTimer.is_stopped():
		shootTimer.start()


func _on_player_detect_body_entered(body: Node3D) -> void:
	playerDetected = true


func _on_shoot_timer_timeout() -> void:
	var currentBullet : bullets = bullet.instantiate()
	activeBullets.add_child(currentBullet)
	currentBullet.player = player
	currentBullet.shootDirection(player.position)


func changeHealth(damage : int):
	health += damage
