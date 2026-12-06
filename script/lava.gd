extends Area3D

@export var damage := -200


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if get_overlapping_bodies().size() == 1:
		get_overlapping_bodies()[0].changeHealth(damage)
