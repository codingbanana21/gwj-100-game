class_name Level
extends Node3D

@onready var coins_label: Label = %CoinsLabel
@onready var win_ui: Control = %WinUI


func _process(_delta: float) -> void:
	coins_label.text = str(Global.coins) + " Coins"
	
	if Global.has_won:
		win_ui.show()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	if Global.coins <= 0:
		if Global.difficulty <= 0:
			Global.coins = 100
			get_tree().reload_current_scene()
		else:
			Global.coins = 50
			get_tree().change_scene_to_file("res://levels/main_menu.tscn")


func _on_restart_button_pressed() -> void:
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")


func _on_restart_button_2_pressed() -> void:
	Global.difficulty += 1
	Global.coins = 50
	Global.has_won = false
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")
