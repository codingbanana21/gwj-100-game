class_name DefaultBody
extends Node3D

@onready var leg_marker_1: Marker3D = $LegMarker1
@onready var leg_marker_2: Marker3D = $LegMarker2

enum STATE {IDLE, MOVE, JUMP}

var body_state: STATE = STATE.IDLE
var leg_rotation: float = 0.0
var leg_rotation_air: float = 0.0

@export var leg_rotation_speed: float = 7.0
@export var leg_rotation_hight: float = 0.2


func _process(delta: float) -> void:
	if body_state == STATE.IDLE:
		leg_rotation = 0.0
		leg_rotation_air = 1.0
		position.y = 0.0
		
		leg_marker_1.rotation = Vector3.ZERO
		leg_marker_2.rotation = Vector3.ZERO
	elif body_state == STATE.MOVE:
		leg_rotation_air = 1.0
		leg_rotation += delta * leg_rotation_speed
		position.y = sin(leg_rotation * 2.0) * leg_rotation_hight
		
		leg_marker_1.rotation = Vector3(sin(leg_rotation),0 ,0)
		leg_marker_2.rotation = Vector3(-sin(leg_rotation),0 ,0)
	elif body_state == STATE.JUMP:
		leg_rotation_air *= 0.95
		
		leg_marker_1.rotation = Vector3(0, 0, -0.8 +leg_rotation_air)
		leg_marker_2.rotation = Vector3(0, 0, 0.8 -leg_rotation_air)
