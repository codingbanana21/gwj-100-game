class_name object
extends StaticBody3D

@onready var audio_stream_player_3d: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var die_timer: Timer = $DieTimer

var dead: bool = false

@export var coins: int = 5
@export var coin_velocity: float = 5.0
@export var coin_offest: float = 0.65
@export var hit_on_death: Node3D


@warning_ignore("unused_parameter")
func hit(hit_damage: int = 1):
	if dead: return
	
	if Global.difficulty >= 2:
		coins = clamp(coins, 0, 3)
	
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
	audio_stream_player_3d.play()
	hide()
	
	if hit_on_death:
		hit_on_death.hit(2)
	
	for child in get_children():
		if child is CollisionShape3D:
			child.disabled = true


func _on_die_timer_timeout() -> void:
	queue_free()
