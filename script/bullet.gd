extends RigidBody3D

class_name bullets

@onready var explosionRadius := $explosionRadius
@onready var dodgeArea := $dodgeArea
@onready var bulletOn := $bullet
@onready var rocketOn := $rocket
@onready var meshRotation := $meshRotation
@onready var bulletMesh := $meshRotation/bulletMesh
@onready var rocketMesh := $meshRotation/rocketMesh
@onready var ramMesh := $meshRotation/RAM
@onready var ramWarning := $meshRotation/RAM/MeshInstance3D
@onready var getFloor : RayCast3D = $RayCast3D
#vfx
@onready var explosion := load("res://scenes/effects/vfx_ground_explosion_01.tscn")

@export var bulletType := type.BULLET
@export var damage := -10
@export var speed := 30

var direction
var player
var isPlayerShooting := false

enum type {
	BULLET,
	EXPLOSIVE,
	RAM
}


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if bulletType == type.BULLET:
		bulletOn.disabled = false
		bulletMesh.show()
	elif bulletType == type.RAM:
		rocketOn.disabled = false
		ramMesh.show()
	else:
		rocketOn.disabled = false
		rocketMesh.show()
	
	if !isPlayerShooting:
		match bulletType:
			type.BULLET:
				linear_velocity = direction * speed
				var colliding = get_colliding_bodies()
				if colliding != []:
					if colliding[0].get("name") == "player":
						player.changeHealth(damage, false, false)
						dodgeArea.monitoring = false
						queue_free()
					else:
						queue_free()
						if position.x > 500 or position.x < -500 or position.y > 500 or position.z > 500 or position.z < -500:
							queue_free()
							print("too far, deleting.")
			type.RAM:
				linear_velocity = Vector3(0, -speed, 0)
				dodgeArea.monitoring = false
				if getFloor.is_colliding():
					ramWarning.global_position.y = getFloor.get_collision_point().y
				
				var colliding = get_colliding_bodies()
				if colliding != []:
					explosionRadius.monitoring = true
					linear_velocity = Vector3(0, 0, 0)
					
					for i in explosionRadius.get_overlapping_bodies().size():
						var bodies : Array = explosionRadius.get_overlapping_bodies()
						if bodies[i].get("name") == "player":
							var diff = global_position - bodies[i].global_position
							bodies[i].velocity = diff.normalized() * delta * -1000
							bodies[i].changeHealth(damage, false, false)
					await get_tree().physics_frame
					queue_free()
					var effect = explosion.instantiate()
					get_parent().add_child(effect)
					effect.global_position = global_position
					effect.emitting = true
		
		
	else:
		linear_velocity = direction * speed
		dodgeArea.monitoring = false
		
		set_collision_mask_value(4, false)
		set_collision_mask_value(2, true)
		var colliding = get_colliding_bodies()
		
		if colliding != []:
			explosionRadius.monitoring = true
			linear_velocity = Vector3(0, 0, 0)
			
			for i in explosionRadius.get_overlapping_bodies().size():
				var bodies : Array = explosionRadius.get_overlapping_bodies()
				if bodies[i].get("name") == "player":
					var diff = global_position - bodies[i].global_position
					bodies[i].velocity = diff.normalized() * delta * -1000
					bodies[i].changeHealth(damage / 4, false, false)
				else:
					#thanks to this thread
					#https://forum.godotengine.org/t/how-do-you-repel-objects-away-form-a-area2d-when-the-objects-are-inside-it/63590
					var diff = global_position - bodies[i].global_position
					bodies[i].velocity = diff.normalized() * delta * -1000
					bodies[i].changeHealth(damage)
			await get_tree().physics_frame
			queue_free()
			var effect = explosion.instantiate()
			get_parent().add_child(effect)
			effect.global_position = global_position
			effect.emitting = true
		if position.x > 300 or position.x < -300 or position.y > 300 or position.z > 300 or position.z < -300:
			queue_free()
			print("too far, deleting.")

func shootDirection(playerPosition : Vector3):
	direction = global_position.direction_to(playerPosition)
	meshRotation.look_at(playerPosition)


func _on_dodge_area_body_exited(body: Node3D) -> void:
	print("dodge")
	if body.get("name") == "player" and player.isDodging:
		player.dodge()
 
