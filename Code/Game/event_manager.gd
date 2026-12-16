extends Node
#EVENT MANAGER!!!!
#Check every tick
#MAIN PHASES FOR EVENTS!!!!
#- IDLE = EVENT CAN HAPPEN
#- WARNING = SUM IS COMING
#- ACTIVE = EVENT HAPPENING
#- COOLDOWN = NO EVENT UNTIL IDLE AGAIN

enum Phase { IDLE, WARNING, ACTIVE, COOLDOWN }

const ASTEROID_SCENE = preload("res://Scenes/Game/asteroid.tscn")

<<<<<<< HEAD
@export_category("Probability")
@export var event_chance: float = 0.5  #% of event chance each tick
=======
@export_category("Probabilita")
@export var event_chance: float = 1  #% of event chance each tick
>>>>>>> 9d38a999c926b3b553c2b6958224ccf46432e7a8
@export var start_year: int = 1  #Events can start only after year 1!

@export_category("Phase Lenght")
@export var warning_time: float = 5.0
@export var active_time: float = 12.0
@export var cooldown_time: float = 30.0
@export_category("ASTEROID RAIN")
@export var spawn_distance: float = 500.0  #Asteroid birth distance
@export var spawn_width: float = 280.0  #Width of spawn
@export var min_spawn_delay: float = 0.3  #Minimum time between different asteroids
@export var max_spawn_delay: float = 0.8  #Maximum time between blallabala the row above

#HERE BE CAREFUL CRAZY AURA!!!
#Ok so here is the list of events.
#TO ADD MORE EVENRS!!! Add the name of the event in the array, then a case in the match of the event functions, so prepare_event(), update_event() e end_event()!!!
var event_list: Array[String] = ["meteor_shower"]

var phase: Phase = Phase.IDLE
var phase_timer: float = 0.0  #Seconds left of the phase
var tick_timer: float = 0.0  #1 second to tick
var current_event: String = ""
var shower_direction: Vector2 = Vector2.ZERO  #VECTOR DIRECTION of the asteroids so they all come from an area and go to the same direction
var spawn_timer: float = 0.0

@onready var main_node: Node = get_parent()
@onready var game_scene: Node2D = $"../GameScene"
@onready var warning_label: Label = $"../CanvasLayer/EventWarning"

func _ready() -> void:
	warning_label.visible = false

func _process(delta: float) -> void:
	if Global.is_paused:
		return
	
	match phase:
		Phase.IDLE:
			tick_timer += delta
			if tick_timer >= 1.0:
				tick_timer -= 1.0
				check_event()
		Phase.WARNING:
			phase_timer -= delta
			#WARNING LABEL APPEAR FLASHING
			if phase_timer <= 0.0:
				warning_label.visible = false
				phase = Phase.ACTIVE
				phase_timer = active_time
		Phase.ACTIVE:
			update_event(delta)
			phase_timer -= delta
			if phase_timer <= 0.0:
				end_event()
				phase = Phase.COOLDOWN
				phase_timer = cooldown_time
		Phase.COOLDOWN:
			phase_timer -= delta
			if phase_timer <= 0.0:
				phase = Phase.IDLE



#Check each tickfor event
func check_event() -> void:
	event_chance = 0.5
	event_chance = event_chance * main_node.timer_years
	#No event start before start_year reaches 1 (even if the mult is 0 the year 0 but you just nevah know)
	if main_node.timer_years < start_year and main_node.timer_centuries == 0:
		return
	if randf_range(0, 100) <= event_chance:
		current_event = event_list.pick_random()
		prepare_event()
		phase = Phase.WARNING
		phase_timer = warning_time
		warning_label.visible = true



#PREPARING THE EVENT, called in warning
func prepare_event() -> void:
	match current_event:
		"meteor_shower":
			#NEW DIRECTION
			shower_direction = Vector2.RIGHT.rotated(randf() * TAU)
			spawn_timer = 0.0
			warning_label.text = "METEOR SHOWER INCOMING!!!"


#EACH FRAME call
func update_event(delta: float) -> void:
	match current_event:
		"meteor_shower":
			spawn_timer -= delta
			if spawn_timer <= 0.0:
				spawn_asteroid()
				spawn_timer = randf_range(min_spawn_delay, max_spawn_delay)


#To end the actual event and get calmer
func end_event() -> void:
	match current_event:
		"meteor_shower":
			pass
	current_event = ""

func spawn_asteroid() -> void:
	#RANDOM SIZE: Using randi_range to set size (incremental percentage of sizes)
	var roll := randi_range(1, 100)
	var size := "small"
	if roll > 90 - main_node.timer_centuries:
		size = "large"
	elif roll > 60 - 2 * main_node.timer_centuries:
		size = "medium"
	#ASTEROIDS COMING
	var side := shower_direction.orthogonal()
	var start_pos := -shower_direction * spawn_distance + side * randf_range(-spawn_width, spawn_width)
	var asteroid = ASTEROID_SCENE.instantiate()
	game_scene.add_child(asteroid)
	asteroid.position = start_pos
	asteroid.setup(size, shower_direction)
