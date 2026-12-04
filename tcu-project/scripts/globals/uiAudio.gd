class_name GlobalAudioPlayer
extends Node

const PITCH : float = 0.85
const VOLUME : float = -8.0

const HOVER_POOL_SIZE : int = 4
const CLICK_POOL_SIZE : int = 4

var hover_players : Array[AudioStreamPlayer] = []
var click_players : Array[AudioStreamPlayer] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # Keeps playing even if the tree is paused
	
	for i in HOVER_POOL_SIZE:
		hover_players.append(makePlayer())
	for i in CLICK_POOL_SIZE:
		click_players.append(makePlayer())

func makePlayer() -> AudioStreamPlayer:
	var player : AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = &"SFX"  # Change to your bus name, or remove this line
	configurePlayer(player) # Change certain values to improve sound
	add_child(player)
	return player

func configurePlayer(player : AudioStreamPlayer):
	player.pitch_scale = PITCH
	player.volume_db = VOLUME

func play(stream : AudioStream, hover : bool = true) -> void:
	if stream == null:
		return
	
	var pool : Array[AudioStreamPlayer] = hover_players if hover else click_players
	
	# Reuse a free player, otherwise steal the first one
	var chosen : AudioStreamPlayer = pool[0]
	for player in pool:
		if not player.playing:
			chosen = player
			break
	
	chosen.stream = stream
	chosen.play()
