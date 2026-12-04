class_name CustomScroll
extends ScrollContainer

func _ready() -> void:
	# Set scrollbar's mouse mode
	var v_scroll := get_v_scroll_bar()
	var h_scroll := get_h_scroll_bar()
	
	# Change the cursor shape on hover
	v_scroll.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	h_scroll.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
