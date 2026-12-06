extends Node3D

@onready var collectBox := $Area3D
@onready var global : globals = get_node("/root/Gobals")
@onready var mesh := $weaponMeshes

@export var whichWeapon := weapon.RIFLE

enum weapon {
	RIFLE,
	SMG,
	SHOTGUN,
	RPG
}


func _ready() -> void:
	match whichWeapon:
		weapon.RIFLE:
			mesh.get_child(0).show()
		weapon.SMG:
			mesh.get_child(1).show()
		weapon.SHOTGUN:
			mesh.get_child(2).show()
		weapon.RPG:
			mesh.get_child(3).show()


func _process(delta: float) -> void:
	mesh.rotate_y(5 * delta)


func _on_area_3d_body_entered(body: Node3D) -> void:
	match whichWeapon:
		weapon.RIFLE:
			if global.rifle == false:
				global.rifle = true
				queue_free()
		weapon.SMG:
			if global.smg == false:
				global.smg = true
				queue_free()
		weapon.SHOTGUN:
			if global.shotgun == false:
				global.shotgun = true
				queue_free()
		weapon.RPG:
			if global.rpg == false:
				global.rpg = true
				queue_free()
