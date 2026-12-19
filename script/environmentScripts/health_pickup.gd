extends Area3D

var x := 0.0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	x += delta
	$MeshInstance3D.position.y = sin(x)


func _on_body_entered(body: Node3D) -> void:
	pass # Replace with function body.
