extends Node3D

@onready var mesh := $mesh
@onready var ram := load("res://assets/models/ram/ram.png")
@onready var ramButEvil := load("res://assets/models/ram/ramButEvil.png")

@export var type := ramType.NORMAL

enum ramType {
	NORMAL,
	EXPLOSIVE
}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	match type:
		ramType.NORMAL:
			mesh.material_override = ram
		ramType.EXPLOSIVE:
			mesh.material_override = ramButEvil
