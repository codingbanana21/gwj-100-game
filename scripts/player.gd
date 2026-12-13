class_name Player
extends CharacterBody3D

@onready var camera: Camera3D = $Camera3D
@onready var hit_box: Area3D = $HitBox
@onready var attack_timer: Timer = $AttackTimer

var body_state: DefaultBody.STATE = DefaultBody.STATE.IDLE

@export var default_body: DefaultBody
@export var gravity: float = 30.0
@export var speed: float = 100.0
@export var jump: float = 9.5
@export var jumps: int = 2
@export var health: int = 4


func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotate_y(event.relative.x * -0.005)
		camera.rotate_x(event.relative.y * 0.005)
		camera.rotation.x = clamp(camera.rotation.x, -PI / 2.0, PI / 2.0)


func _physics_process(delta):
	if Input.is_action_just_pressed("exit"):
		get_tree().quit()
	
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
		jumps = 2
	elif velocity.y > -30.0:
		velocity.y -= gravity * delta
		body_state = DefaultBody.STATE.JUMP
	
	if Input.is_action_just_pressed("jump") and jumps > 0:
		jumps -= 1
		velocity.y = jump
	
	if Input.is_action_just_pressed("attack") and !body_state == DefaultBody.STATE.ATTACKING:
		body_state = DefaultBody.STATE.ATTACKING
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
		default_body.animation_player.play("hit")
