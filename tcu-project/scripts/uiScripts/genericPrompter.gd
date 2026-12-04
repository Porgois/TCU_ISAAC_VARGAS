class_name GenericPrompter
extends Control

# Emitted once the player submits their text.
signal input_saved(text: String)

@export var no_response_wait_time : float = 5.0
@export var fadein_duration : float = 3.0
@export var guide_text : RichTextLabel = null
@export var guide_text_show_timer : Timer = null

@export var input_field : LineEdit = null
@export var done_button : Button = null

# A label that mirrors what the player types
@export var typed_display : RichTextLabel = null
var previous_text : String = ""

func _ready() -> void:
	done_button.pressed.connect(_on_done_button_pressed)
	input_field.text_submitted.connect(_on_text_submitted)
	input_field.text_changed.connect(_on_input_text_changed)
	
	# If mirroring, hide the LineEdit's own text so it isn't drawn twice
	if typed_display:
		input_field.add_theme_color_override("font_color", Color.TRANSPARENT)
		input_field.add_theme_color_override("font_placeholder_color", Color.TRANSPARENT)
	
	input_field.grab_focus()

# Called before using the prompter again
func reset(placeholder_text: String = "") -> void:
	input_field.text = ""
	previous_text = ""
	if typed_display:
		typed_display.text = ""
	if placeholder_text != "":
		input_field.placeholder_text = placeholder_text
	input_field.grab_focus()

#region TYPING
func _on_input_text_changed(new_text : String) -> void:
	# Only react to a single added character (ignores deletions and large pastes)
	if new_text.length() == previous_text.length() + 1:
		var typed_char : String = new_text[new_text.length() - 1]
		_onCharacterTyped(typed_char)
	
	previous_text = new_text
	
	if typed_display:
		typed_display.text = new_text

func _onCharacterTyped(character : String) -> void:
	var is_punctuation : bool = character in CharacterInterpreter.PUNCTUATION_CHARACTERS
	var is_silent : bool = character in CharacterInterpreter.SILENT_CHARACTERS
	
	# Spaces, quotes, etc. stay quiet; punctuation and real characters make sound
	if is_silent and not is_punctuation:
		return
	
	PlayerVoice.playCharacter(character, is_punctuation)
#endregion

#region GUIDE TEXT
func enableGuideText(text : String = ""):
	# Set relevant guide text values (wait-time and visibility)
	guide_text_show_timer.wait_time = no_response_wait_time
	guide_text_show_timer.start()
	
	setGuideText(text)
	guide_text.modulate.a = 0.0 # Set to transparent
	guide_text.show()

func guideTextFadeIn():
	var tween = create_tween()
	tween.tween_property(guide_text, "modulate:a", 1.0, fadein_duration) # Fades in over n seconds

func setGuideText(new_text : String = ""):
	guide_text.text = new_text

#endregion

#region SIGNALS
func _on_done_button_pressed() -> void:
	_submit(input_field.text)

func _on_text_submitted(new_text: String) -> void:
	_submit(new_text)

func _submit(text: String) -> void:
	input_saved.emit(text)

# Wait until n seconds have passed before showing the guide text
func _on_guide_prompt_wait_timer_timeout() -> void:
	guideTextFadeIn()
#endregion
