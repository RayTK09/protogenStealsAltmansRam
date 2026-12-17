extends Area3D

@export var health := 100

var healthLeft : int


func _ready() -> void:
	healthLeft = health


func _process(_delta: float) -> void:
	if get_overlapping_bodies().size() > 0:
		if healthLeft > 0 and $Timer.time_left == 0.0 and Input.is_action_pressed("interact"):
			$Timer.start()
	
	if healthLeft <= 90:
		%health.frame = 1
	if healthLeft <= 80:
		%health.frame = 2
	if healthLeft <= 70:
		%health.frame = 3
	if healthLeft <= 60:
		%health.frame = 4
	if healthLeft <= 50:
		%health.frame = 5
	if healthLeft <= 40:
		%health.frame = 6
	if healthLeft <= 30:
		%health.frame = 7
	if healthLeft <= 20:
		%health.frame = 8
	if healthLeft <= 10:
		%health.frame = 9
	if healthLeft == 0:
		%health.frame = 10


func _on_timer_timeout() -> void:
	if get_overlapping_bodies().get(0).health == 100:
		pass
	else:
		get_overlapping_bodies().get(0).changeHealth(1, false, true)
		healthLeft -= 1
		print(healthLeft)
