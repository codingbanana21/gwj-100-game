class_name Level
extends Node3D

@onready var coins_label: Label = %CoinsLabel

func _process(_delta: float) -> void:
	coins_label.text = str(Global.coins) + " Coins"
	
	if Global.coins <= 0:
		if Global.difficulty <= 0:
			Global.coins = 100
			get_tree().reload_current_scene()
		else:
			Global.coins = 50
			get_tree().change_scene_to_file("res://main_menu.tscn")
