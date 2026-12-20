extends Node3D

@onready var rayCast : RayCast3D = get_child(0)
@onready var mesh : MeshInstance3D = get_child(1)

@export var playerPosition : CharacterBody3D
@export var playerDistance : float


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	rayCast.target_position = playerPosition.global_position - position
	playerDistance = position.distance_to(playerPosition.position)
