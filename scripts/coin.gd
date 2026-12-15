class_name Coin
extends RigidBody3D

@onready var audio_stream_player_3d: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var die_timer: Timer = $DieTimer
@onready var point: Node3D = %Point

@export var coin_value: int = 10


func _process(delta: float) -> void:
	point.rotate_x(1.0 * delta)
	point.rotate_y(1.0 * delta)


func _on_area_3d_body_entered(_body: Node3D) -> void:
	Global.coins += coin_value
	die_timer.start()
	audio_stream_player_3d.play()
	hide()


func _on_die_timer_timeout() -> void:
	queue_free()
