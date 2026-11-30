extends RigidBody3D

class_name bullets

@onready var checkCollision := $checkCollision

@export var bulletType := type.BULLET
@export var damage := -10
@export var speed := 20

var direction
var player

enum type {
	BULLET,
	EXPLOSIVE
}


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	linear_velocity = direction * speed
	var colliding = checkCollision.get_overlapping_bodies()
	if colliding != []:
		if colliding[0].get("name") == "player":
			player.changeHealth(damage)
			queue_free()
		else:
			queue_free()


func shootDirection(playerPosition : Vector3):
	direction = global_position.direction_to(playerPosition)
	print(direction)
