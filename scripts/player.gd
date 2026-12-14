class_name Player
extends CharacterBody3D

@onready var camera: Camera3D = $Camera3D
@onready var hit_box: Area3D = $HitBox
@onready var ray_cast_3d: RayCast3D = $RayCast3D
@onready var hit_sound: AudioStreamPlayer3D = $HitSound
@onready var attack_sound: AudioStreamPlayer3D = $AttackSound
@onready var attack_timer: Timer = $AttackTimer

var body_state: DefaultBody.STATE = DefaultBody.STATE.IDLE
var coins: int = 5
var coin_velocity: float = 5.0
var coin_offest: float = 1.0
var jumps: int

@export var default_body: DefaultBody
@export var gravity: float = 30.0
@export var speed: float = 130.0
@export var jump_hight: float = 9.5
@export var max_jumps: int = 2
@export var health: int = 4
@export var long_range: bool = false


func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotate_y(event.relative.x * -0.005)
		camera.rotate_x(event.relative.y * 0.005)
		camera.rotation.x = clamp(camera.rotation.x, -PI / 2.0, PI / 2.0)



func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("exit"):
		get_tree().quit()
	
	if health <= 0:
		for i in range(coins):
			var new_coin: Coin = load("res://scenes/bronze_coin.tscn").instantiate()
			get_parent().add_child(new_coin)
			new_coin.global_position = global_position
			new_coin.rotation.y = i * (360.0 / coins)
			new_coin.linear_velocity = -new_coin.transform.basis.z * coin_velocity
			new_coin.global_position += -new_coin.transform.basis.z * coin_offest
			new_coin.linear_velocity.y = 3.0
		health = 4


func _physics_process(delta):
	if attack_timer.is_stopped():
		var input_dir = Input.get_vector("right", "left", "down", "up")
		var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		
		if direction:
			body_state = DefaultBody.STATE.MOVE
			velocity.x += direction.x * speed * delta
			velocity.z += direction.z * speed * delta
		else:
			body_state = DefaultBody.STATE.IDLE
	
	if is_on_floor():
		jumps = max_jumps
	elif velocity.y > -30.0:
		velocity.y -= gravity * delta
		body_state = DefaultBody.STATE.JUMP
	
	if Input.is_action_just_pressed("jump") and jumps > 0:
		jumps -= 1
		velocity.y = jump_hight
	
	if Input.is_action_just_pressed("attack") and !body_state == DefaultBody.STATE.ATTACKING:
		body_state = DefaultBody.STATE.ATTACKING
		attack_sound.play()
		
		if long_range:
			if ray_cast_3d.is_colliding():
				ray_cast_3d.get_collider().hit()
		
		for body in hit_box.get_overlapping_bodies():
			body.hit()
		
		attack_timer.start()
	
	move_and_slide()
	velocity.x *= 0.7
	velocity.z *= 0.7
	
	default_body.body_state = body_state


func hit():
	if !default_body.animation_player.is_playing():
		health -= 1
		hit_sound.play()
		default_body.animation_player.play("hit")
