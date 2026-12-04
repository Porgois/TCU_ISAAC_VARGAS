class_name MainMenu
extends Control

var start_scene_path : String = "res://scenes/worlds/generalEnvironment.tscn"
var template_load_scene_path : String =  "res://scenes/Menus/TemplateLoadingMenu.tscn"
var create_scene_path : String = "res://scenes/menus/customQuizzesMenu.tscn"

#region SIGNALS

func _on_start_pressed() -> void:
	TransitionManager.change_scene(start_scene_path)
	TeacherGlobal.tutorial_selected = false

func _on_load_pressed() -> void:
	TransitionManager.change_scene(template_load_scene_path, Global.default_transition_wait_time)

func _on_create_pressed() -> void:
	TransitionManager.change_scene(create_scene_path, Global.default_transition_wait_time)

func _on_tutorial_pressed() -> void:
	TeacherGlobal.tutorial_selected = true
	TransitionManager.change_scene(start_scene_path)

func _on_exit_pressed() -> void:
	if await ConfirmationModal.ask("QUIT", "Are you sure you want to exit the application?"):
		get_tree().quit()

#endregion
