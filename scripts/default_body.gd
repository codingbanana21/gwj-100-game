class_name DefaultBody
extends Node3D

@onready var leg_marker_1: Marker3D = $LegMarker1
@onready var leg_marker_2: Marker3D = $LegMarker2
@onready var arm_marker_1: Marker3D = $ArmMarker1
@onready var arm_marker_2: Marker3D = $ArmMarker2
@onready var animation_player: AnimationPlayer = $AnimationPlayer

enum STATE {IDLE, MOVE, JUMP, ATTACKING}

@export var leg_rotation_speed: float = 8.0
@export var leg_rotation_hight: float = 0.25
@export var arm_attacking_speed: float = 11.0

var body_state: STATE = STATE.IDLE
var leg_rotation: float = 0.0
var leg_rotation_air: float = 0.0
var arm_rotation_attack: float = 0.0


func _process(delta: float) -> void:
	if body_state == STATE.IDLE:
		leg_rotation = 0.0
		leg_rotation_air = 1.0
		arm_rotation_attack = 0.0
		position.y = 0.0
		
		arm_marker_1.rotation = Vector3.ZERO
		arm_marker_2.rotation = Vector3.ZERO
		leg_marker_1.rotation = Vector3.ZERO
		leg_marker_2.rotation = Vector3.ZERO
	elif body_state == STATE.MOVE:
		leg_rotation += delta * leg_rotation_speed
		leg_rotation_air = 1.0
		arm_rotation_attack = 0.0
		position.y = sin(leg_rotation * 2.0) * leg_rotation_hight
		
		arm_marker_1.rotation = Vector3(sin(leg_rotation), 0 ,0)
		arm_marker_2.rotation = Vector3(-sin(leg_rotation), 0 ,0)
		leg_marker_1.rotation = Vector3(sin(leg_rotation), 0 ,0)
		leg_marker_2.rotation = Vector3(-sin(leg_rotation), 0 ,0)
	elif body_state == STATE.JUMP:
		leg_rotation = 0.0
		leg_rotation_air *= 0.95
		arm_rotation_attack = 0.0
		position.y = 0.0
		
		arm_marker_1.rotation = Vector3(0, 0, -0.8 + leg_rotation_air)
		arm_marker_2.rotation = Vector3(0, 0, 0.8 - leg_rotation_air)
		leg_marker_1.rotation = Vector3(0, 0, -0.8 + leg_rotation_air)
		leg_marker_2.rotation = Vector3(0, 0, 0.8 - leg_rotation_air)
	elif body_state == STATE.ATTACKING:
		leg_rotation = 0.0
		leg_rotation_air = 1.0
		arm_rotation_attack += delta * arm_attacking_speed
		position.y = 0.0
		
		arm_marker_1.rotation = Vector3(-sin(arm_rotation_attack), 0 , sin(arm_rotation_attack))
		arm_marker_2.rotation = Vector3.ZERO
		leg_marker_1.rotation = Vector3.ZERO
		leg_marker_2.rotation = Vector3.ZERO
