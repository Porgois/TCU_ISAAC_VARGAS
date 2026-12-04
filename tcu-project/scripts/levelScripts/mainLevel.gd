class_name MainLevel
extends Node3D

var quiz_ui_scene = preload("res://scenes/ui/QuestionsUI.tscn")
@export var parent_node : Node3D = null
@export var game_randomizer : LevelRandomizer = null

func _ready() -> void:
	# Random teacher & classroom
	setup()
	
	# Quiz interface
	var quiz_ui = quiz_ui_scene.instantiate()
	self.add_child(quiz_ui)
	
	setupVoices()

func setupVoices():
	CharacterVoice.setVoice(QuizManager.current_teacher.teacher_resource.voice_pitch)
	PlayerVoice.setVoice(PlayerVoice.default_pitch, 0.6)

# Spawns random teacher inside a random classroom
func setup():
	var teacher : Teacher = game_randomizer.getRandomTeacher()
	var classroom : Classroom = game_randomizer.getRandomClassroom()
	parent_node.add_child(classroom)
	
	classroom.placeTeacher(teacher)
