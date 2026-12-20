extends CharacterBody3D

class_name player

const SPEED := 7.0
const JUMP_VELOCITY := 6
const DASH := 20

@onready var global : globals = get_node("/root/Gobals")
@onready var camZPivot := $zPivot
@onready var camera := $zPivot/Camera3D
@onready var weaponNode : weapons = $zPivot/Camera3D/weapons
@onready var animationPlayer := $AnimationPlayer
@onready var shader := $Control/shader
#labels
@onready var currentWeaponLabel := $Control/AspectRatioContainer/Label
@onready var currentAmmo := $Control/AspectRatioContainer/ammo
@onready var printHealth := $Control/AspectRatioContainer/health
@onready var printDefense := $Control/AspectRatioContainer/defense
#death control
@onready var deathScreen := $Control/death
#wallrun stuff
@onready var wallrunTimer := $wallrunTimer
@onready var detectLeft := $detectwallLeft
@onready var detectRight := $detectwallRight
#rockets
@onready var rocketNode := $zPivot/Camera3D/rocket
@onready var bullet := preload("res://scenes/bullet.tscn")
#sfx
@onready var audioTimer := $playAudio
@onready var audioPlayer := $AudioStreamPlayer
@onready var walkSFX := load("res://assets/sounds/walk.wav")
@onready var wallrunSFX := load("res://assets/sounds/wallrun.wav")


var health := 100
var defense := 50
var currentSpeed := SPEED
var speedMod := 1.0
var isDodging := false
var rotY : float
var rotX : float
var currentPlayerState : playerState = playerState.PLAY
#more wallrun stuff
var doubleJump := false
var canWallrun := true
var wallNormal
var lastWallTouched
var latch := false
var wallrunning := false
var hitAlpha := 0.0
var viewBob := 0.0

enum playerState {
	PLAY,
	PAUSE,
	CUTSCENE,
	DEAD
}


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	weaponNode.currentWeapon = weaponNode.weapon.PISTOL
	currentWeaponLabel.text = weaponNode.weaponName
	currentAmmo.text = str(weaponNode.ammo)
	printHealth.text = "health: " + str(health)
	printDefense.text = "defense: " + str(defense)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and currentPlayerState == playerState.PLAY:
		rotX -= event.screen_relative.x * global.mouseSens
		rotY -= event.screen_relative.y * global.mouseSens
		transform.basis = Basis()
		camera.transform.basis = Basis()
		rotate_y(rotX)
		camera.rotate_x(rotY)
			
		camera.rotation.x = clampf(camera.rotation.x, -(PI / 2), PI / 2)
		rotY = clampf(rotY, -(PI / 2), PI / 2)
	
	if Input.is_action_just_pressed("esc") and currentPlayerState != playerState.PAUSE and currentPlayerState != playerState.DEAD:
		await get_tree().physics_frame
		currentPlayerState = playerState.PAUSE
		Engine.time_scale = 0
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif Input.is_action_just_pressed("esc") and currentPlayerState == playerState.PAUSE and currentPlayerState != playerState.DEAD:
		await get_tree().physics_frame
		currentPlayerState = playerState.PLAY
		Engine.time_scale = 1
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	if Input.is_action_just_pressed("crouch"):
		animationPlayer.play("crouch")
		speedMod = 0.5
	elif Input.is_action_just_released("crouch"):
		animationPlayer.play_backwards("crouch")
		speedMod = 1
	
	#change weapons
	if Input.is_action_just_pressed("changeWeaponNext") and weaponNode.scrollTimeout.is_stopped():
		weaponNode.changeWeapon(1, false)
		weaponNode.scrollTimeout.start()
		currentWeaponLabel.text = weaponNode.weaponName
	elif Input.is_action_just_pressed("changeWeaponPrevious") and weaponNode.scrollTimeout.is_stopped():
		weaponNode.changeWeapon(-1, false)
		weaponNode.scrollTimeout.start()
		currentWeaponLabel.text = weaponNode.weaponName
	
	#switch with numbers
	if Input.is_action_just_pressed("switch weapon - 1"):
		weaponNode.changeWeapon(weaponNode.weapon.PISTOL, true)
		currentWeaponLabel.text = weaponNode.weaponName
	elif Input.is_action_just_pressed("switch weapon - 2"):
		weaponNode.changeWeapon(weaponNode.weapon.ASSULT_RIFLE, true)
		currentWeaponLabel.text = weaponNode.weaponName
	elif Input.is_action_just_pressed("switch weapon - 3"):
		weaponNode.changeWeapon(weaponNode.weapon.SMG, true)
		currentWeaponLabel.text = weaponNode.weaponName
	elif Input.is_action_just_pressed("switch weapon - 4"):
		weaponNode.changeWeapon(weaponNode.weapon.SHOTGUN, true)
		currentWeaponLabel.text = weaponNode.weaponName
	elif Input.is_action_just_pressed("switch weapon - 5"):
		weaponNode.changeWeapon(weaponNode.weapon.ROCKET_LAUNCHER, true)
		currentWeaponLabel.text = weaponNode.weaponName
	
	#rockets
	if Input.is_action_just_pressed("fire") and weaponNode.currentWeapon == weaponNode.weapon.ROCKET_LAUNCHER and weaponNode.reloadTimer.is_stopped():
		var rocket : bullets = bullet.instantiate()
		rocket.bulletType = rocket.type.EXPLOSIVE
		rocket.isPlayerShooting = true
		rocket.damage = -weaponNode.damage
		get_parent().add_child(rocket)
		rocket.global_position = rocketNode.global_position
		rocket.direction = -camera.global_transform.basis.z
		rocket.rotation = camera.global_rotation


func _process(_delta: float) -> void:
	#https://www.youtube.com/watch?v=aw142MrJVyc
	weaponNode.mesh.subCam.global_transform = camera.global_transform


func _physics_process(delta: float) -> void:
	if !is_on_floor():
		velocity += get_gravity() * delta
	
	if currentPlayerState == playerState.PLAY:
		
		currentAmmo.text = str(weaponNode.ammo)
		# Handle jump.
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY
		elif Input.is_action_just_pressed("jump") and !is_on_floor() and !doubleJump:
			velocity.y = JUMP_VELOCITY
			doubleJump = true
		
		if is_on_floor():
			doubleJump = false
			lastWallTouched = null
			wallrunTimer.stop()
		elif !is_on_floor() and !is_on_wall():
			wallrunTimer.stop()
			wallrunning = false
			speedMod = 1
			
		if !wallrunning:
			camZPivot.rotation.z = 0
		
		hitAlpha -= delta
		shader.get_material().set_shader_parameter("alpha", hitAlpha)
		if hitAlpha < 0:
			hitAlpha = 0
		
		if health <= 0:
			currentPlayerState = playerState.DEAD
			deathScreen.show()
			weaponNode.hide()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			weaponNode.disableFire = true
			
		if is_on_floor() and audioPlayer.stream != walkSFX:
			audioPlayer.stream = walkSFX
		
		if wallrunning and audioPlayer.stream != wallrunSFX:
			audioPlayer.stream = wallrunSFX
		
		if !is_on_floor() and !wallrunning:
			audioPlayer.stream = null
		
		var input_dir := Input.get_vector("left", "right", "forward", "backward")
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		
		
		#dodge/dash
		if Input.is_action_just_pressed("dodge") and $dodgeCooldown.is_stopped() and direction:
			$dodgeCooldown.start()
			currentSpeed = DASH
			isDodging = true
			await get_tree().create_timer(0.2).timeout
			currentSpeed = SPEED
			isDodging = false
		if direction:
			velocity.x = (currentSpeed * speedMod) * direction.x
			velocity.z = (currentSpeed * speedMod) * direction.z
			weaponNode.mesh.position.x = sin(3 * viewBob) / 10
			weaponNode.mesh.position.y = sin(viewBob) / 30
			viewBob += delta
			#play sound when moving
			if audioTimer.time_left == 0:
				audioTimer.start()
		else:
			audioTimer.stop()
			velocity.x = 0
			velocity.z = 0
			weaponNode.mesh.position.x = lerp(weaponNode.mesh.position.x, 0.0, 0.1)
			weaponNode.mesh.position.y = lerp(weaponNode.mesh.position.y, 0.0, 0.1)
			viewBob = 0
		
		move_and_slide()
		
		#print(velocity)
		#wallrunning
		#thank you garbaj :)
		#https://www.youtube.com/watch?v=tF36jenSDD4
		wallrun(direction, delta)


func wallrun(direction, _delta):
	camZPivot.rotation.z = lerpf(camZPivot.rotation.z , 0, 0.3)
	if is_on_wall():
		wallNormal = get_slide_collision(0)
	
	if is_on_wall() and !is_on_floor() and direction and canWallrun and lastWallTouched != wallNormal.get_collider_rid():
		#print("isWallrunning")
		velocity.y = 0
		wallrunning = true
		speedMod = 1.2
		#originally was going to use the dot product of the player and the wall to change the lean direction.
		#it did not work out
		camZPivot.rotation.z = clampf(camZPivot.rotation.z, deg_to_rad(-15), deg_to_rad(15))
		if detectLeft.is_colliding():
			camZPivot.rotation.z = lerpf(camZPivot.rotation.z ,deg_to_rad(-15), 0.3)
		elif detectRight.is_colliding():
			camZPivot.rotation.z = lerpf(camZPivot.rotation.z ,deg_to_rad(15), 0.3)
		
		if wallrunTimer.is_stopped():
			wallrunTimer.start()
		
		if Input.is_action_just_pressed("jump"):
			canWallrun = false
			velocity.y = JUMP_VELOCITY
			doubleJump = false
			lastWallTouched = wallNormal.get_collider_rid()
			wallrunTimer.stop()
			wallrunning = false
			camZPivot.rotation.z = lerpf(camZPivot.rotation.z , 0, 0.3)
			speedMod = 1
			await get_tree().create_timer(0.1).timeout
			canWallrun = true
		
		if wallrunTimer.time_left <= 0.1:
			#print("timeout")
			canWallrun = false
			doubleJump = false
			lastWallTouched = wallNormal.get_collider_rid()
			wallrunTimer.stop()
			wallrunning = false
			camZPivot.rotation.z = lerpf(camZPivot.rotation.z , 0, 0.3)
			speedMod = 1
			await get_tree().create_timer(0.1).timeout
			canWallrun = true


func changeHealth(damage : int, chargeShield : bool, healing : bool):
	if chargeShield:
		defense += damage
	elif healing:
		health += damage
		if health > 100:
			health = 100
	else:
		var getRemainder
		hitAlpha = 0.5
		%shieldCooldown.start()
		%shieldRecharge.stop()
		if defense != 0:
			shader.get_material().set_shader_parameter("hitColor", Vector3(0, 0, 1))
			defense += damage / 2
			if defense < 0:
				getRemainder = defense
				health += getRemainder
				defense = 0
		else:
			health += damage
			shader.get_material().set_shader_parameter("hitColor", Vector3(1, 0, 0))
			shader.get_material().set_shader_parameter("alpha", hitAlpha)
	
	printHealth.text = "health: " + str(health)
	printDefense.text = "defense: " + str(defense)


func dodge():
	
	set_collision_layer_value(4, false)
	await get_tree().create_timer(0.5).timeout
	set_collision_layer_value(4, true)
	
	Engine.time_scale = 0.5
	await get_tree().create_timer(1).timeout
	Engine.time_scale = 1


func _on_button_pressed() -> void:
	get_tree().reload_current_scene()


func _on_play_audio_timeout() -> void:
	audioPlayer.pitch_scale = randf_range(0.95, 1.05)
	audioPlayer.play()


func _on_shield_recharge_timeout() -> void:
	if defense > 49:
		%shieldRecharge.stop()
	else:
		changeHealth(1, true, false)


func _on_shield_cooldown_timeout() -> void:
	%shieldRecharge.start()
