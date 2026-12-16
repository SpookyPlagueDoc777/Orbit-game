class_name Asteroid
extends Node2D

const HIT_SOUND = preload("res://Audio/SFX/damage.wav")
const SMALL_TEXTURE = preload("res://Textures/Asteroids/asteroid_small.png")
const MEDIUM_TEXTURE = preload("res://Textures/Asteroids/asteroid_medium.png")
const LARGE_TEXTURE = preload("res://Textures/Asteroids/asteroid_large.png")

const PLANET_RADIUS: float = 60.0  #Planet on the center, this value is useful cuz it tells me when the asteroid is in cotnact with the planet and destroys it (like a boss)
const SATELLITE_RADIUS: float = 5.0  #Satellite size to get if it hit
const MAX_DISTANCE: float = 1000.0  #Render of the asteroid, then poof

var direction: Vector2 = Vector2.ZERO
var speed: float = 0.0
var spin: float = 0.0
var damage: float = 0.0
var hits_left: int = 0  #Satellites that needs to be hit 
var radius: float = 0.0
var hit_satellites: Array = []  #Already hit assteroids
var dead: bool = false

@onready var sprite: Sprite2D = $Sprite2D

#CREATION ASTEROIS
func setup(size: String, dir: Vector2) -> void:
	direction = dir
	speed = randf_range(150.0, 300.0)
	spin = randf_range(-3.0, 3.0)
	match size:
		"small":
			sprite.texture = SMALL_TEXTURE  #10 px
			damage = 0.3
			hits_left = 1
		"medium":
			sprite.texture = MEDIUM_TEXTURE  #12 px
			damage = 0.5
			hits_left = 2
		"large":
			sprite.texture = LARGE_TEXTURE  #16 px
			damage = 1.0
			hits_left = 3
	radius = sprite.texture.get_width() / 2.0


func _physics_process(delta: float) -> void:
	if Global.is_paused or dead:
		return
	
	position += direction * speed * delta
	sprite.rotation += spin * delta
	check_satellites()
	#Planet is stronk, desroys asteroid
	if position.length() < PLANET_RADIUS + radius:
		explode(false)
	elif position.length() > MAX_DISTANCE:
		queue_free()

#CHECK FOR SAT
func check_satellites() -> void:
	for sat in get_tree().get_nodes_in_group("SatelliteGroup"):
		if dead:
			return
		if not sat.inorbit or sat.health <= 0.0:
			continue
		if sat in hit_satellites:
			continue

		if global_position.distance_to(sat.global_position) < radius + SATELLITE_RADIUS:
			hit_satellites.append(sat)
			sat.take_damage(damage)
			hits_left -= 1
			if hits_left <= 0:
				explode(true)
			else:
				#NOT TERMINAL HIT, asteroid keep going
				sprite.modulate = Color(3, 3, 3)
				create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.15)


func explode(play_sound: bool) -> void:
	if dead:
		return
	dead = true
	if play_sound:
		var sfx := AudioStreamPlayer2D.new()
		sfx.stream = HIT_SOUND
		get_tree().current_scene.add_child(sfx)
		sfx.global_position = global_position
		sfx.play()
		sfx.finished.connect(sfx.queue_free)
	
	var tw := create_tween()
	tw.tween_property(self, "scale", scale * 1.6, 0.15)
	tw.parallel().tween_property(self, "modulate:a", 0.0, 0.15)
	tw.tween_callback(queue_free)
