class_name SummaryItem
extends HBoxContainer

@export var type_text : RichTextLabel
@export var question_text : RichTextLabel
@export var correct_text : RichTextLabel

# Sets item text values based on a given question
func setTextValues(question : Question = null):
	self.type_text.text = str(question.Type.keys()[question.type]).to_upper()
	self.question_text.text = question.question
	self.correct_text.text = formatCorrectTextValue(question.was_answered_correctly)

func formatCorrectTextValue(value : bool = false) -> String:
	var text : String = ""
	if value:
		text = "✓"
	else:
		text = "✗"
	
	return text
