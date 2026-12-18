class_name Player
extends CharacterBody3D

@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D
@onready var camera: Camera3D = $Camera3D
@onready var hit_box: Area3D = $HitBox
@onready var ray_cast_3d: RayCast3D = $RayCast3D
@onready var hit_sound: AudioStreamPlayer3D = $HitSound
@onready var attack_sound: AudioStreamPlayer3D = $AttackSound
@onready var attack_timer: Timer = $AttackTimer

var body_state: DefaultBody.STATE = DefaultBody.STATE.IDLE
var coin_velocity: float = 5.0
var coin_offest: float = 1.0
var jumps: int
var next_path_position: Vector3

@export var is_playing: bool = true
@export var other_player: Player
@export var default_body: DefaultBody
@export var gravity: float = 30.0
@export var speed: float = 130.0
@export var jump_hight: float = 9.5
@export var max_jumps: int = 2
@export var health: int = 4
@export var long_range: bool = false
@export var dash: bool = false
@export var ground_pound: bool = false


func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotate_y(event.relative.x * -0.005)
		camera.rotate_x(event.relative.y * 0.005)
		camera.rotation.x = clamp(camera.rotation.x, -PI / 2.0, PI / 2.0)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("exit") and is_playing:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		
		push_error("FIX THIS")
		get_tree().quit()
	
	if Input.is_action_just_pressed("swap"):
		is_playing = !is_playing
	
	if is_playing:
		camera.current = true
	else:
		camera.current = false
	
	if health <= 0:
		health = 4
		
		if is_playing:
			Global.coins = int(Global.coins * 0.5)
			var coins_droped: int = int(Global.coins / 10.0)
			Global.coins = snappedi(Global.coins - 5, 10)
			
			for i in range(coins_droped):
				var new_coin: Coin = load("res://scenes/bronze_coin.tscn").instantiate()
				get_parent().add_child(new_coin)
				new_coin.global_position = global_position
				new_coin.rotation.y = i * (360.0 / coins_droped)
				new_coin.linear_velocity = -new_coin.transform.basis.z * coin_velocity
				new_coin.global_position += -new_coin.transform.basis.z * coin_offest
				new_coin.linear_velocity.y = 3.0


func _physics_process(delta):
	if attack_timer.is_stopped():
		if is_playing:
			var input_dir = Input.get_vector("right", "left", "down", "up")
			var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
			
			if direction:
				body_state = DefaultBody.STATE.MOVE
				velocity.x += direction.x * speed * delta
				velocity.z += direction.z * speed * delta
			else:
				body_state = DefaultBody.STATE.IDLE
			
		elif other_player:
			next_path_position = navigation_agent.get_next_path_position()
			
			if !navigation_agent.is_navigation_finished():
				velocity.x += global_position.direction_to(next_path_position).x * speed * delta * 2.0
				velocity.z += global_position.direction_to(next_path_position).z * speed * delta * 2.0
				body_state = DefaultBody.STATE.MOVE
			else:
				body_state = DefaultBody.STATE.IDLE
	
	if is_on_floor():
		jumps = max_jumps
		
	elif velocity.y > -30.0:
		velocity.y -= gravity * delta
		body_state = DefaultBody.STATE.JUMP
	
	if is_playing:
		if Input.is_action_just_pressed("jump") and jumps > 0:
			jumps -= 1
			velocity.y = jump_hight
		
		if Input.is_action_just_pressed("attack") and !body_state == DefaultBody.STATE.ATTACKING:
			body_state = DefaultBody.STATE.ATTACKING
			attack_sound.play()
			
			if !is_on_floor() and dash:
				velocity.x *= 15.0
				velocity.z *= 15.0
			
			if !is_on_floor() and ground_pound:
				velocity.x *= 15.0
				velocity.z *= 15.0
				velocity.y = -12.0
			
			if long_range:
				if ray_cast_3d.is_colliding():
					ray_cast_3d.get_collider().hit()
			
			for body in hit_box.get_overlapping_bodies():
				body.hit()
			
			attack_timer.start()
	elif other_player:
		if is_on_floor() and is_on_wall():
			velocity.y = jump_hight * 2.0
		
		look_at(other_player.global_position)
		rotate_y(PI)
		rotation.x = 0.0
	
	move_and_slide()
	velocity.x *= 0.7
	velocity.z *= 0.7
	
	default_body.body_state = body_state


func hit(hit_damage: int = 1):
	if !default_body.animation_player.is_playing():
		health -= hit_damage
		hit_sound.play()
		default_body.animation_player.play("hit")


func _on_timer_timeout() -> void:
	if other_player and !is_playing:
		if global_position.distance_squared_to(other_player.global_position) >= 300.0:
			navigation_agent.set_target_position(other_player.global_position)
