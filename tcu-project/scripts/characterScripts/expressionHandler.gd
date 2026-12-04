class_name ExpressionHandler
extends Node

# Animators
@export var eye_animator : AnimationPlayer = null
@export var mouth_animator : AnimationPlayer = null
@export var body_animator : AnimationPlayer = null
@export var body_animation_tree : AnimationTree = null

# Blink
@export var blink_timer : Timer = null
@export var blink_frequency : Vector2 = Vector2.ZERO # X -> min, Y -> max

# Emotions
enum EMOTION {
	NEUTRAL, # 0
	ANGRY, # 1
	SAD, # 2
	HAPPY # 3
}

# Reactions
enum ReactionMode { ALL, POSITIVE_ONLY, NEGATIVE_ONLY, NONE }
const BODY_STATE_NEUTRAL : String = "Body_neutral"
const BODY_STATE_ANGRY : String = "Body_angry"
const BODY_STATE_HAPPY : String = "Body_happy"

# Per-part emotions
var eye_emotion : EMOTION = EMOTION.NEUTRAL
var mouth_emotion : EMOTION = EMOTION.NEUTRAL
var body_emotion : EMOTION = EMOTION.NEUTRAL

# Overall emotion (last one set through changeEmotion)
var current_emotion : EMOTION = EMOTION.NEUTRAL

func _ready() -> void:
	ExpressionGlobal.setExpressionHandler(self) # Set to self for later use
	setRandomTimerTime()
	
	# Set blink state
	play_blink_animation()

#region BASICS

# Sets timers time to a random value between blink_frequency min and max
func setRandomTimerTime():
	var new_time : float = randf_range(blink_frequency.x, blink_frequency.y)
	blink_timer.wait_time = new_time

# Maps an emotion to its animation prefix ("" if there is none)
func getEmotionPrefix(emotion : EMOTION) -> String:
	match emotion:
		EMOTION.NEUTRAL: return "neutral"
		EMOTION.HAPPY: return "happy"
		EMOTION.ANGRY: return "angry"
		_: return ""

# Sets the emotion of ALL parts (eyes, mouth, body)
func changeEmotion(new_emotion : EMOTION = EMOTION.NEUTRAL, play : bool = true):
	current_emotion = new_emotion
	eye_emotion = new_emotion
	mouth_emotion = new_emotion
	body_emotion = new_emotion
	print("[EXPRESSION HANDLER] Set new emotion to: ", current_emotion, ".\n")
	
	if play:
		play_eye_animation()
		play_body_animation()
		# Mouth animation only plays while speaking, it picks up mouth_emotion then

# Reroute reaction handling
func reactToResult(mode : ReactionMode, correct : bool) -> bool:
	if not shouldReact(mode, correct):
		return false
	if correct:
		triggerPositiveReaction()
	else:
		triggerNegativeReaction()
	return true

#endregion

#region REACTIONS

# Decides the extent of the teacher's reaction (only positive, only negative, both, neither)
func shouldReact(mode : ReactionMode, correct : bool) -> bool:
	match mode:
		ReactionMode.ALL: return true
		ReactionMode.POSITIVE_ONLY: return correct
		ReactionMode.NEGATIVE_ONLY: return not correct
		_: return false

#endregion

#region RESPONSES
func resetToNeutral() -> void:
	if isFullyNeutral():
		return
	triggerNeutralReaction()

func isFullyNeutral() -> bool:
	return eye_emotion == EMOTION.NEUTRAL \
		and mouth_emotion == EMOTION.NEUTRAL \
		and body_emotion == EMOTION.NEUTRAL

func triggerPositiveReaction():
	changeEmotion(EMOTION.HAPPY)

func triggerNeutralReaction():
	changeEmotion(EMOTION.NEUTRAL)

func triggerNegativeReaction():
	changeEmotion(EMOTION.ANGRY)

#endregion

#region SEPARATE ANIMATIONS
# Each of these changes only ONE part and leaves the others untouched.

func changeEyeEmotion(new_emotion : EMOTION = EMOTION.NEUTRAL, play : bool = true):
	eye_emotion = new_emotion
	print("[EXPRESSION HANDLER] Set eye emotion to: ", eye_emotion, ".\n")
	if play:
		play_eye_animation()

func changeBodyEmotion(new_emotion : EMOTION = EMOTION.NEUTRAL, play : bool = true):
	body_emotion = new_emotion
	print("[EXPRESSION HANDLER] Set body emotion to: ", body_emotion, ".\n")
	if play:
		play_body_animation()

# The mouth only animates while speaking, so this just stores the emotion.
# Pass play = true to start the speak animation right away.
func changeMouthEmotion(new_emotion : EMOTION = EMOTION.NEUTRAL, play : bool = false):
	mouth_emotion = new_emotion
	print("[EXPRESSION HANDLER] Set mouth emotion to: ", mouth_emotion, ".\n")
	if play:
		play_speak_animation()

#endregion

#region ANIMATIONS
# Play eye animation according to eye emotion
func play_eye_animation():
	if eye_animator == null:
		printerr("[EXPRESSION HANDLER] Error: No eye animation player has been set!\n")
		return
	
	var animation_prefix : String = getEmotionPrefix(eye_emotion)
	if animation_prefix == "":
		return
	
	eye_animator.play("EyeAnimations/" + animation_prefix + "_eyes")

# Play blink animation according to eye emotion
func play_blink_animation():
	if eye_animator == null:
		printerr("[EXPRESSION HANDLER] Error: No eye animation player has been set!\n")
		return
	
	var animation_prefix : String = getEmotionPrefix(eye_emotion)
	if animation_prefix == "":
		return
	
	# Only play if it exists
	if eye_animator.has_animation("EyeAnimations/" + animation_prefix + "_blink"):
		eye_animator.play("EyeAnimations/" + animation_prefix + "_blink")

# Play speak animation according to mouth emotion
func play_speak_animation():
	if mouth_animator == null:
		printerr("[EXPRESSION HANDLER] Error: No mouth animation player has been set!\n")
		return
	
	var animation_prefix : String = getEmotionPrefix(mouth_emotion)
	if animation_prefix == "":
		return
	
	mouth_animator.play("MouthAnimations/" + animation_prefix + "_speak")

# Play body animation according to body emotion
func play_body_animation():
	if body_animation_tree == null:
		printerr("[EXPRESSION HANDLER] Error: No body animation tree has been set!\n")
		return

	var playback := body_animation_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	if playback == null:
		printerr("[EXPRESSION HANDLER] Error: Body animation tree has no state machine playback!\n")
		return

	match body_emotion:
		EMOTION.NEUTRAL:
			body_animation_tree.set("parameters/conditions/to_neutral", true)
		EMOTION.HAPPY:
			body_animation_tree.set("parameters/conditions/to_neutral", false)
			playback.start(BODY_STATE_HAPPY)
		EMOTION.ANGRY:
			body_animation_tree.set("parameters/conditions/to_neutral", false)
			playback.start(BODY_STATE_ANGRY)

# Converts a name like "happy" to its EMOTION value (NEUTRAL if unknown)
func emotionFromString(emotion_name : String) -> EMOTION:
	match emotion_name.to_lower():
		"happy": return EMOTION.HAPPY
		"angry": return EMOTION.ANGRY
		"sad": return EMOTION.SAD
		_: return EMOTION.NEUTRAL

#endregion

#region SIGNALS

# Sets new random wait time and starts again
func _on_blink_timer_timeout() -> void:
	# Blink
	play_blink_animation()
	
	# Timer reset
	setRandomTimerTime()
	blink_timer.start()

#endregion
