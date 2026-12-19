extends Area3D

@export var healAmount : int = 30

var x := 0.0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	x += delta
	$MeshInstance3D.position.y = sin(x) / 4
	$MeshInstance3D.rotation.y = sin(x)


func _on_body_entered(body: Node3D) -> void:
	if body.health < 100:
		body.changeHealth(healAmount, false, true)
		queue_free()
