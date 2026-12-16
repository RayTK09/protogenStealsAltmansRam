extends Area3D

@export var health := 100

var healthLeft : int


func _ready() -> void:
	healthLeft = health


func _process(_delta: float) -> void:
	if get_overlapping_bodies().size() > 0:
		if healthLeft > 0 and $Timer.time_left == 0.0 and Input.is_action_pressed("interact"):
			$Timer.start()
			giveHealth()
		else:
			$Timer.stop()
	else:
		$Timer.stop()

func giveHealth():
	get_overlapping_bodies().get(0).changeHealth(1, false, true)
	healthLeft -= 1
	print(healthLeft)


func _on_timer_timeout() -> void:
	get_overlapping_bodies().get(0).changeHealth(1, false, true)
	healthLeft -= 1
	print(healthLeft)
