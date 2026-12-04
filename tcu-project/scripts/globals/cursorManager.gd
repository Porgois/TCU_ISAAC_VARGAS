class_name CursorHandler
extends Node

# Cursors
const NORMAL_CURSOR = preload("res://textures/UI/Cursors/normal_cursor.png")
const HOVER_CURSOR = preload("res://textures/UI/Cursors/hover_cursor.png")
const TEXT_CURSOR = preload("res://textures/UI/Cursors/text_cursor.png")

func _ready() -> void:
	# Set text cursors
	Input.set_custom_mouse_cursor(TEXT_CURSOR, Input.CURSOR_IBEAM)
	Input.set_custom_mouse_cursor(HOVER_CURSOR, Input.CURSOR_POINTING_HAND)
