class_name LetterReader
extends Node

const EXTRA_INDEX : int = 26

@export var audio_character_array : Array[AudioStream] # 0 (a) - 25 (z), 26 extra, 27 punctuation
@export var default_pitch : float = 1.5
@export_range(0.0, 1.0) var default_volume : float = 1.0

var audio_player : AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	audio_player = AudioStreamPlayer.new()
	audio_player.pitch_scale = default_pitch
	audio_player.volume_db = linear_to_db(default_volume)
	add_child(audio_player)

func setVoice(pitch : float = 1.5, volume : float = 1.0) -> void:
	audio_player.pitch_scale = pitch
	audio_player.volume_db = linear_to_db(volume)

func playCharacterSound(audio_index : int = 0) -> void:
	if audio_index < 0 or audio_index >= audio_character_array.size():
		return
	audio_player.stream = audio_character_array[audio_index]
	audio_player.play()

func characterToIndex(character : String) -> int:
	if character.is_empty():
		return EXTRA_INDEX
	return character.to_upper().unicode_at(0) - 65 # 65 = "A"

func playCharacter(character : String, is_punctuation : bool = false) -> void:
	if is_punctuation:
		playCharacterSound(audio_character_array.size() - 1)
		return
	
	var character_index : int = characterToIndex(character)
	if character_index < 0 or character_index > 25:
		character_index = EXTRA_INDEX
	
	playCharacterSound(character_index)
