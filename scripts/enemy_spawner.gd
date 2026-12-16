class_name EnemySpawner
extends Node3D

@onready var timer: Timer = $Timer

@export var time: float = 5.0
@export var enemy: String = "res://scenes/enemy_soldier.tscn"


func _on_timer_timeout() -> void:
	var new_enemy: Enemy = load(enemy).instantiate()
	get_parent().add_child(new_enemy)
	new_enemy.global_position = global_position
	timer.start(time)
