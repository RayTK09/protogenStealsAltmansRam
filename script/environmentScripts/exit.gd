@tool
extends Area3D

@onready var mesh := $MeshInstance3D
@onready var collision := $CollisionShape3D
@onready var light := $OmniLight3D

@export var levelChange : String
@export var exitSize : Vector3
@export var lightRange := 5.0
@export var lightEnergy := 3.5


func _ready() -> void:
	mesh.mesh.size = exitSize
	collision.shape.size = exitSize
	light.omni_range = lightRange
	light.light_energy = lightEnergy


func _on_body_entered(_body: Node3D) -> void:
	get_tree().change_scene_to_file(levelChange)
