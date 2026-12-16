extends Node

var bg_music = load("res://Audio/SFX/click.wav")

func _ready():
	pass

func play_music():
	$music.stream = bg_music
	$music.play()
