class_name Level
extends Node3D

@onready var coins_label: Label = %CoinsLabel
@onready var win_ui: Control = %WinUI
@onready var win_label: Label = %WinLabel


func _process(_delta: float) -> void:
	coins_label.text = str(Global.coins) + " Coins"
	
	if Global.has_won:
		win_ui.show()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		
		if Global.difficulty == 1:
			win_label.text = "You win again! \n But can you do it with less coins?"
		elif Global.difficulty == 2:
			win_label.text = "You win again! \n But can you do it with harder enemys?"
		elif Global.difficulty == 3:
			win_label.text = "You win again! \n I give up..."

	
	if Global.coins <= 0:
		if Global.difficulty <= 0:
			Global.coins = 100
			get_tree().reload_current_scene()
		else:
			Global.coins = 50
			get_tree().change_scene_to_file("res://levels/main_menu.tscn")


func _on_restart_button_pressed() -> void:
	Global.coins = 100
	Global.has_won = false
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")


func _on_restart_button_2_pressed() -> void:
	Global.difficulty += 1
	Global.coins = 50
	Global.has_won = false
	get_tree().change_scene_to_file("res://levels/main_menu.tscn")
