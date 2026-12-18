class_name Enemy
extends CharacterBody3D

@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D
@onready var attack_timer: Timer = $AttackTimer
@onready var hit_box: Area3D = $HitBox
@onready var hit_sound: AudioStreamPlayer3D = $HitSound
@onready var die_timer: Timer = $DieTimer

var body_state: DefaultBody.STATE = DefaultBody.STATE.IDLE
var next_path_position: Vector3
var dead: bool = false

@export var default_body: DefaultBody
@export var target: Node3D
@export var gravity: float = 30.0
@export var speed: float = 80.0
@export var jump_hight: float = 11.0
@export var health: int = 2
@export var damage: int = 1
@export var see_range: float = 1200.0
@export var boss: bool = false

@export_group("Coins")
@export var coins: int = 7
@export var coin_velocity: float = 5.0
@export var coin_offest: float = 0.65


func _ready() -> void:
	if Global.difficulty >= 2:
		coins = clamp(coins, 0, 5)
	
	if Global.difficulty >= 3:
		health = int(health * 1.5)
		damage = int(damage * 1.5)
		speed *= 1.5
	
	if Global.difficulty >= 4:
		health = int(health * Global.difficulty)
		damage = int(damage * Global.difficulty)
		speed *= 2.0


func _process(_delta: float) -> void:
	if dead: return
	
	if Global.has_won:
		health = 0
	
	if health <= 0:
		for i in range(coins):
			var new_coin: Coin = load("res://scenes/bronze_coin.tscn").instantiate()
			get_parent().add_child(new_coin)
			new_coin.global_position = global_position
			new_coin.rotation.y = i * (360.0 / coins)
			new_coin.linear_velocity = -new_coin.transform.basis.z * coin_velocity
			new_coin.global_position += -new_coin.transform.basis.z * coin_offest
			new_coin.linear_velocity.y = 3.0
		
		dead = true
		die_timer.start()
		hide()
		
		if boss:
			Global.has_won = true
		
		for child in get_children():
			if child is CollisionShape3D:
				child.disabled = true


func _physics_process(delta):
	if dead: return
	
	if attack_timer.is_stopped():
		next_path_position = navigation_agent.get_next_path_position()
		
		if !navigation_agent.is_navigation_finished():
			velocity.x += global_position.direction_to(next_path_position).x * speed * delta
			velocity.z += global_position.direction_to(next_path_position).z * speed * delta
			body_state = DefaultBody.STATE.MOVE
		else:
			body_state = DefaultBody.STATE.IDLE
	
	if velocity.y > -30.0 and !is_on_floor():
		velocity.y -= gravity * delta
		body_state = DefaultBody.STATE.JUMP
	
	if is_on_floor() and is_on_wall(): 
		velocity.y = jump_hight
	
	if target:
		look_at(target.global_position)
		rotate_y(PI)
		rotation.x = 0.0
	
	move_and_slide()
	velocity.x *= 0.7
	velocity.z *= 0.7
	
	if !body_state == DefaultBody.STATE.ATTACKING and target and global_position.distance_squared_to(target.global_position) <= see_range:
		for body in hit_box.get_overlapping_bodies():
			body_state = DefaultBody.STATE.ATTACKING
			attack_timer.start()
	
	default_body.body_state = body_state


func hit(hit_damage: int = 1):
	if !default_body.animation_player.is_playing() and !dead:
		health -= hit_damage
		hit_sound.play()
		default_body.animation_player.play("hit")
		get_new_taget()


func _on_timer_timeout() -> void:
	if dead: return
	
	if target:
		if global_position.distance_squared_to(target.global_position) <= see_range:
			navigation_agent.set_target_position(target.global_position)
		else:
			get_new_taget()
	else:
		get_new_taget()


func get_new_taget():
	if dead: return
	
	var player_range: float = INF
	
	for player: Node3D in get_tree().get_nodes_in_group("Player"):
		if global_position.distance_squared_to(player.global_position) < player_range:
			player_range = global_position.distance_squared_to(player.global_position)
			target = player


func _on_attack_timer_timeout() -> void:
	if dead: return
	
	body_state = DefaultBody.STATE.MOVE
	
	for body in hit_box.get_overlapping_bodies():
		body.hit(damage)


func _on_die_timer_timeout() -> void:
	queue_free()
