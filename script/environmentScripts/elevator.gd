extends StaticBody3D

var start := false


func _process(delta: float) -> void:
	if start:
		position.y += delta * 2
	else:
		position.y = lerp(position.y, 0.09, 0.1)


func _on_area_3d_body_entered(body: Node3D) -> void:
	start = true


func _on_area_3d_body_exited(body: Node3D) -> void:
	start = false
