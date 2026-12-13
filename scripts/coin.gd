class_name Coin
extends RigidBody3D

@onready var point: Node3D = %Point


func _process(delta: float) -> void:
	point.rotate_x(1.0 * delta)
	point.rotate_y(1.0 * delta)


func _on_area_3d_body_entered(_body: Node3D) -> void:
	queue_free()
