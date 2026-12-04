class_name GeneralButton
extends Button

#region AUDIO
@export var hover_sound : AudioStream
@export var click_sound : AudioStream
#endregion

@export var button_label : RichTextLabel

@export var changes_font_color : bool = false
@export var default_color : Color = Color("#2d1221")
@export var selected_color : Color = Color("#e8c100")
var original_font_shadow_color : Color = Color.WHITE
var transparent_color : Color = Color(0, 0, 0, 0)

func _ready() -> void:
	# Connects button to all its different signals
	setupSignals()
	
	if changes_font_color:
		changeLabelColor(default_color)
		original_font_shadow_color = button_label.get_theme_color("font_shadow_color")
		changeLabelShadow(transparent_color)

func setText(new_text : String = " "):
	if button_label:
		button_label.text = new_text
		
func changeLabelColor(new_color : Color = Color.RED):
	if button_label:
		button_label.add_theme_color_override("default_color", new_color)

func changeLabelShadow(new_shadow_color : Color = Color.YELLOW):
	if button_label:
		button_label.add_theme_color_override("font_shadow_color", new_shadow_color)

func playAudio(hover : bool = true):
	AudioManager.play(hover_sound if hover else click_sound, hover)

#region SIGNALS

func setupSignals():
	self.mouse_entered.connect(onMouseEntered)
	self.mouse_exited.connect(onMouseExited)
	self.pressed.connect(onPressed)

func onMouseEntered():
	playAudio(true) # Hover

	if changes_font_color: # Selected
		changeLabelColor(selected_color)
		changeLabelShadow(original_font_shadow_color)

func onMouseExited():
	if changes_font_color: # Unselected
		changeLabelColor(default_color)
		changeLabelShadow(transparent_color)

func onPressed():
	playAudio(false) # Click
#endregion
