class_name TransitionHandler
extends CanvasLayer

@export var transition_screen : ColorRect
@export var animation_player : AnimationPlayer
var transition_wait_time : float = 1.5
signal transition_completed

func _ready() -> void:
	transition_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	transition_screen.mouse_default_cursor_shape = Control.CURSOR_ARROW

func fadeToBlack(wait_time : float = transition_wait_time) -> void:
	transition_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	if animation_player.has_animation("FadeToBlack"):
		animation_player.play("FadeToBlack")
		await get_tree().create_timer(wait_time).timeout

func fadeFromBlack() -> void:
	if animation_player.has_animation("FadeFromBlack"):
		animation_player.play("FadeFromBlack")
		await animation_player.animation_finished
	transition_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE

func change_scene(path: String, wait_time : float = transition_wait_time) -> void:
	await fadeToBlack(wait_time)
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await fadeFromBlack()
	transition_completed.emit()
