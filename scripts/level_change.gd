class_name LevelChange
extends Area3D

@export var level: String = "res://levels/level_1_room_1.tscn"


func _on_body_entered(_body: Node3D) -> void:
	get_tree().change_scene_to_file.call_deferred(level)
