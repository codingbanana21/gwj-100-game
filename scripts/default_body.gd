class_name DefaultBody
extends CharacterBody3D

@onready var leg_1: MeshInstance3D = %Leg1
@onready var leg_2: MeshInstance3D = %Leg2


enum STATE {IDLE, MOVE, JUMP}

var body_state: STATE = STATE.IDLE


func _process(delta: float) -> void:
	if body_state == STATE.MOVE:
		leg_1.rotation.x += delta
