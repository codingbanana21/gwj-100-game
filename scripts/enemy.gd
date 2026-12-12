class_name Enemy
extends CharacterBody3D

@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D
@onready var default_body: DefaultBody = $DefaultBody
@onready var attack_timer: Timer = $AttackTimer

var body_state: DefaultBody.STATE = DefaultBody.STATE.IDLE

@export var target: Player
@export var gravity: float = 30.0
@export var speed: float = 100.0
@export var jump: float = 11.0


func _physics_process(delta):
	if attack_timer.is_stopped():
		var current_agent_position: Vector3 = global_position
		var next_path_position: Vector3 = navigation_agent.get_next_path_position()
		
		if !navigation_agent.is_navigation_finished():
			velocity.x += current_agent_position.direction_to(next_path_position).x * speed * delta
			velocity.z += current_agent_position.direction_to(next_path_position).z * speed * delta
			body_state = DefaultBody.STATE.MOVE
		else:
			body_state = DefaultBody.STATE.IDLE
	
	if velocity.y > -30.0 and !is_on_floor():
		velocity.y -= gravity * delta
		body_state = DefaultBody.STATE.JUMP
	
	if is_on_floor() and is_on_wall():
		velocity.y = jump
	
	look_at(target.global_position)
	rotate_y(PI)
	rotation.x = 0.0
	
	move_and_slide()
	velocity.x *= 0.7
	velocity.z *= 0.7
	
	default_body.body_state = body_state


func hit():
	default_body.animation_player.play("hit")


func _on_timer_timeout() -> void:
	navigation_agent.set_target_position(target.global_position)
