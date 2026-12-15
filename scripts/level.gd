class_name Level
extends Node3D

@onready var coins_label: Label = %CoinsLabel

func _process(_delta: float) -> void:
	coins_label.text = str(Global.coins)
