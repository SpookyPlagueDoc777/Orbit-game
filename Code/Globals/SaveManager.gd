extends Node
# ---------------------------------------------------------------------------
# SaveManager - Autoload singleton
# ---------------------------------------------------------------------------

const SAVE_PATH := "user://save_game.dat"

signal save_completed
signal load_completed(success: bool)

func save_game(satellites_parent: Node = null, main_scene: Node = null) -> void:
	var save_file = FileAccess.open("user://save_game.dat", FileAccess.WRITE)
	if save_file == null:
		push_error("Could not open save file for reading.")
		return
		
	if satellites_parent == null:
		satellites_parent = _get_satellites_parent()
	if main_scene == null:
		main_scene = get_tree().current_scene

	# --- Global (meta) progress ---
	save_file.store_var(Global.spin_speed)
	save_file.store_var(Global.energy)
	save_file.store_var(Global.time_limit_c)
	save_file.store_var(Global.time_limit_y)
	save_file.store_var(Global.time_limit_d)
	save_file.store_var(Global.quota)
	save_file.store_var(Global.upgrade_all)

	# --- Workshop / Global Upgrades (Add any global upgrade tracking here) ---
	if "upgrades_list" in Global:
		save_file.store_var(Global.upgrades_list)
	if "tech_level" in Global:
		save_file.store_var(Global.tech_level)

	# --- Playtime ---
	if main_scene:
		#print("Ciao sono qui")
		save_file.store_var(main_scene.TimerDays)
		save_file.store_var(main_scene.TimerYears)
		save_file.store_var(main_scene.TimerCenturies)

	# --- Active satellites ---
	
	var satellites: Array = get_tree().get_nodes_in_group("SatelliteGroup")
	var satellite_data: Array = []
	for sat in satellites:
		
		print("Save: " + sat.scene_file_path)
		print("Save: " + sat.satellitename)
		print("Save: " + sat.satellitetype)
		print("Save: " + str(sat.health))
		print("Save: " + str(sat.orbitradius))
		print("Save: " + str(sat.facesplanet))
		print("Save: " + str(sat.baseangle))
		print("Save: " + str(sat.satenergyprod))
		print("Save: " + str(sat.satenergylaunch))
		print("Save: " + str(sat.satspinprod))
		print("Save: " + str(sat.orbitspeed))
		print("Save: " + str(sat.launchanimation))
		print("Save: " + str(sat.upgrade))
		
		
		satellite_data.append({
			"scene_path": sat.scene_file_path, 
			"satellitename": sat.satellitename,
			"satellitetype": sat.satellitetype,
			"health": sat.health,
			"orbitradius": sat.orbitradius,
			"facesplanet": sat.facesplanet,
			"baseangle": sat.baseangle,
			"satenergyprod": sat.satenergyprod,
			"satenergylaunch": sat.satenergylaunch,
			"satspinprod": sat.satspinprod,
			"orbitspeed": sat.orbitspeed,
			"launchanimation": sat.launchanimation,
			"upgrade": sat.upgrade,
			# Store optional custom upgrade arrays or levels per satellite
			"upgrade_level": sat.get("upgrade_level") if "upgrade_level" in sat else 0,
		})

	save_file.store_var(satellite_data)
	#print("Game saved to ", SAVE_PATH)
	save_file.close()
	save_completed.emit()


func load_game(satellites_parent: Node = null, main_scene: Node = null) -> bool:
	var save_file = FileAccess.open("user://save_game.dat", FileAccess.READ)
	if save_file == null:
		push_error("Could not open save file for reading.")
		return false
	
	if satellites_parent == null:
		satellites_parent = _get_satellites_parent()
	if main_scene == null:
		main_scene = get_tree().current_scene

	#if err != OK:
	#	push_warning("No save file found (or failed to load): %s" % err)
	#	load_completed.emit(false)
	#	return false

	# --- Global (meta) progress ---

	Global.spin_speed = save_file.get_var()
	Global.energy = save_file.get_var()
	Global.time_limit_c = save_file.get_var()
	Global.time_limit_y = save_file.get_var()
	Global.time_limit_d = save_file.get_var()
	Global.quota = save_file.get_var()
	Global.upgrade_all = save_file.get_var()
	Global.is_paused = true 

	# --- Workshop / Global Upgrades ---
	if "upgrades_list" in Global:
		Global.upgrades_list = save_file.get_var()
	if "tech_level" in Global:
		Global.tech_level = save_file.get_var()

	# --- Playtime ---
	if main_scene:
		main_scene.TimerDays = save_file.get_var()
		main_scene.TimerYears = save_file.get_var()
		main_scene.TimerCenturies = save_file.get_var()

	# --- Clear any satellites currently in the scene before recreating ---
	for sat in get_tree().get_nodes_in_group("SatelliteGroup"):
		sat.queue_free()

	# --- Recreate saved satellites ---
	var satellite_data: Array = save_file.get_var()
	for data in satellite_data:
		var scene_path: String = data.get("scene_path", "")
		if scene_path == "" or not ResourceLoader.exists(scene_path):
			push_warning("SaveManager: skipping a satellite, scene not found: %s" % scene_path)
			continue

		var sat = load(scene_path).instantiate()
		satellites_parent.add_child(sat)
		
	
		print("scene_path: " + data.get("scene_path", ""))
		print("satellitename: " + data.get("satellitename", ""))
		print("satellitetype: " + data.get("satellitetype", ""))
		print("health: " + str(data.get("health", 0.0)))
		print("orbitradius: " + str(data.get("orbitradius", 0.0)))
		print("facesplanet: " + str(data.get("facesplanet", false)))
		print("baseangle: " + str(data.get("baseangle", PI / 4)))
		print("satenergyprod: " + str(data.get("satenergyprod", 0)))
		print("satenergylaunch: " + str(data.get("satenergylaunch", 0)))
		print("satspinprod: " + str(data.get("satspinprod", 0.0)))
		print("orbitspeed: " + str(data.get("orbitspeed", 0.0)))
		print("launchanimation: " + str(data.get("launchanimation", false)))
		print("upgrade: " + str(data.get("upgrade", 0)))
		

		sat.satellitename = data.get("satellitename", "")
		sat.satellitetype = data.get("satellitetype", "")
		sat.health = data.get("health", 0.0)
		sat.orbitradius = data.get("orbitradius", 0.0)
		sat.facesplanet = data.get("facesplanet", false)
		sat.baseangle = data.get("baseangle", PI / 4.0)
		sat.satenergyprod = data.get("satenergyprod", 0)
		sat.satenergylaunch = data.get("satenergylaunch", 0)
		sat.satspinprod = data.get("satspinprod", 0.0)
		sat.orbitspeed = data.get("orbitspeed", 0.0)
		sat.launchanimation = false
		sat.upgrade = data.get("upgrade", 0)
		
		if "upgrade_level" in sat:
			sat.upgrade_level = data.get("upgrade_level", 0)

		
		sat.position = Vector2(
			sat.orbitradius * cos(sat.baseangle - PI / 2.0),
			sat.orbitradius * sin(sat.baseangle - PI / 2.0)
		)
		
		if sat.has_method("apply_upgrades"):
			sat.apply_upgrades()

		sat.spin_satellite()
		sat.add_to_group("SatelliteGroup")

	load_completed.emit(true)
	return true


## Quick check for menus ("Continue" button, etc.)
func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)

func _get_satellites_parent() -> Node:
	var container := get_tree().get_first_node_in_group("satellites_container")
	if container:
		return container
	push_error("SaveManager: couldn't find a node in group 'satellites_container' - add your Satellites container node to that group in the editor, or pass it manually to save_game()/load_game().")
	return get_tree().current_scene
