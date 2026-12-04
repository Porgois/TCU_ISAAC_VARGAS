class_name ExpressionManager
extends Node

var expression_handler : ExpressionHandler = null

func setExpressionHandler(handler : ExpressionHandler) -> void:
	expression_handler = handler

func setEyeEmotion(emotion_name : String) -> void:
	if expression_handler == null: return
	expression_handler.changeEyeEmotion(expression_handler.emotionFromString(emotion_name))

func setBodyEmotion(emotion_name : String) -> void:
	if expression_handler == null: return
	expression_handler.changeBodyEmotion(expression_handler.emotionFromString(emotion_name))

func setMouthEmotion(emotion_name : String) -> void:
	if expression_handler == null: return
	expression_handler.changeMouthEmotion(expression_handler.emotionFromString(emotion_name))

func setEmotion(emotion_name : String) -> void:
	if expression_handler == null: return
	expression_handler.changeEmotion(expression_handler.emotionFromString(emotion_name))

#region EXPRESSION_HANDLER

func resetExpression():
	if expression_handler:
		expression_handler.triggerNeutralReaction()

#endregion
