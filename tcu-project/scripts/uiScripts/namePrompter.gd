class_name NamePrompter
extends GenericPrompter

@export var input_menu : Control = null
@export var transition_duration : float = 0.1

var submitted : bool = false

# Override the base submit to add the name-specific behavior
func _submit(text : String) -> void:
	if submitted:
		return # Enter + button click shouldn't run this twice
	submitted = true
	
	QuizManager.setUserName(text)
	
	if input_menu:
		input_menu.hide()
	
	await get_tree().create_timer(transition_duration).timeout
	super._submit(text) # Emits input_saved(text)
	queue_free()
