class_name QuizUI
extends Control

@export var quiz_canvas_layer : CanvasLayer

func _ready() -> void:
	Global.setQuizUiContainer(quiz_canvas_layer)
	setup()

func setup():
	await TransitionManager.transition_completed
	
	# Setup dialogue
	var selected_dialogue : DialogueResource = null
	if TeacherGlobal.tutorial_selected:
		selected_dialogue = QuizManager.current_teacher.getTutorialDialogue()
	else:
		selected_dialogue = QuizManager.current_teacher.getDialogue()
	
	# Setup general values
	if QuizManager.current_teacher:
		var balloon = DialogueManager.show_dialogue_balloon(selected_dialogue, "start")
		QuizManager.active_balloon = balloon
	else:
		printerr("[QUIZ UI] ERROR: Current teacher is empty!\n")
