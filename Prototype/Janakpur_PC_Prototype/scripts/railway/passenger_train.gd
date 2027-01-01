extends Node3D
## Original Procedural Passenger Train (1 Locomotive + 2 Coaches) & AI Controller (Phase 26).
## Runs on the z = -235.0 corridor between x = -280 and x = +280, stopping at Janakpur Station (x = 132).

signal train_state_changed(state_name: String)
signal train_doors_changed(is_open: bool)

enum TrainState { ACCELERATING, CRUISING, BRAKING, STOPPED_AT_STATION, DEPARTING }

const TRACK_Z: float = -235.0
const MIN_X: float = -265.0
const MAX_X: float = 280.0
const STATION_STOP_X: float = 132.0
const CRUISE_SPEED: float = 16.0
const ACCEL_RATE: float = 4.2
const BRAKE_RATE: float = 5.5
const STATION_WAIT_SEC: float = 7.0

var current_state: TrainState = TrainState.ACCELERATING
var direction: int = 1 # +1 = Eastbound, -1 = Westbound
var current_speed: float = 0.0
var doors_open: bool = false
var boarded_player: CharacterBody3D = null

var locomotive: Node3D = null
var coaches: Array[Node3D] = []
var _wheels: Array[Node3D] = []
var _door_nodes: Array[Node3D] = []
var _headlight_spot: SpotLight3D = null
var _headlight_mat: StandardMaterial3D = null
var _taillight_mat: StandardMaterial3D = null

var _station_timer: float = 0.0
var _stop_served_this_leg: bool = false
var _rumble_timer: float = 0.0
var _horn_played_for_crossing: bool = false
var _ride_cam: Camera3D = null

func _ready() -> void:
	_build_train()
	locomotive.position = Vector3(-180.0, 0.24, TRACK_Z)
	_sync_coaches(0.0)

func _build_train() -> void:
	var cream := StandardMaterial3D.new()
	cream.albedo_color = Color(0.92, 0.89, 0.80)
	cream.roughness = 0.45

	var crimson := StandardMaterial3D.new()
	crimson.albedo_color = Color(0.68, 0.16, 0.16)
	crimson.roughness = 0.42

	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.86, 0.68, 0.20)
	gold.metallic = 0.55
	gold.roughness = 0.35

	var dark_steel := StandardMaterial3D.new()
	dark_steel.albedo_color = Color(0.18, 0.19, 0.22)
	dark_steel.metallic = 0.7
	dark_steel.roughness = 0.45

	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.16, 0.24, 0.32)
	glass.roughness = 0.18

	_headlight_mat = StandardMaterial3D.new()
	_headlight_mat.albedo_color = Color(1.0, 0.96, 0.82)
	_headlight_mat.emission_enabled = true
	_headlight_mat.emission = Color(1.0, 0.95, 0.78)
	_headlight_mat.emission_energy_multiplier = 0.6

	_taillight_mat = StandardMaterial3D.new()
	_taillight_mat.albedo_color = Color(0.95, 0.18, 0.14)
	_taillight_mat.emission_enabled = true
	_taillight_mat.emission = Color(0.95, 0.15, 0.10)
	_taillight_mat.emission_energy_multiplier = 0.8

	# 1. Locomotive (13.6m long along X)
	locomotive = Node3D.new()
	locomotive.name = "Locomotive"
	add_child(locomotive)

	_add_box(locomotive, "Chassis", Vector3(0, 0.55, 0), Vector3(13.4, 0.45, 3.0), dark_steel, true)
	_add_box(locomotive, "Body", Vector3(-0.4, 2.05, 0), Vector3(12.2, 2.55, 2.95), crimson, true)
	_add_box(locomotive, "Stripe", Vector3(-0.4, 1.55, 0), Vector3(12.3, 0.28, 3.02), gold, false)
	_add_box(locomotive, "Nose", Vector3(6.1, 1.55, 0), Vector3(1.2, 1.55, 2.85), crimson, false)
	_add_box(locomotive, "CabWindshield", Vector3(5.65, 2.65, 0), Vector3(0.25, 0.85, 2.35), glass, false)
	_add_box(locomotive, "RoofUnit", Vector3(-0.8, 3.50, 0), Vector3(8.5, 0.35, 2.1), dark_steel, false)
	_add_box(locomotive, "Headlight", Vector3(6.72, 1.85, 0), Vector3(0.12, 0.35, 0.65), _headlight_mat, false)
	_add_box(locomotive, "CouplerRear", Vector3(-7.0, 0.65, 0), Vector3(0.9, 0.22, 0.32), dark_steel, false)
	_add_bogies(locomotive, [-4.2, 4.2], dark_steel)

	_headlight_spot = SpotLight3D.new()
	_headlight_spot.name = "TrainHeadlight"
	_headlight_spot.position = Vector3(6.8, 1.9, 0)
	_headlight_spot.rotation.y = -PI * 0.5
	_headlight_spot.spot_range = 48.0
	_headlight_spot.spot_angle = 32.0
	_headlight_spot.light_energy = 2.6
	_headlight_spot.light_color = Color(1.0, 0.95, 0.82)
	_headlight_spot.shadow_enabled = false
	_headlight_spot.visible = false
	locomotive.add_child(_headlight_spot)

	# 2. Two Passenger Coaches (13.0m each)
	for i in 2:
		var coach := Node3D.new()
		coach.name = "PassengerCoach_%d" % (i + 1)
		add_child(coach)
		_add_box(coach, "Chassis", Vector3(0, 0.55, 0), Vector3(13.0, 0.42, 3.0), dark_steel, true)
		_add_box(coach, "Body", Vector3(0, 2.05, 0), Vector3(12.8, 2.55, 2.95), cream, true)
		_add_box(coach, "LowerBand", Vector3(0, 1.15, 0), Vector3(12.86, 0.65, 3.0), crimson, false)
		_add_box(coach, "GoldTrim", Vector3(0, 1.55, 0), Vector3(12.88, 0.14, 3.02), gold, false)
		_add_box(coach, "Roof", Vector3(0, 3.45, 0), Vector3(12.6, 0.28, 2.8), dark_steel, false)
		_add_box(coach, "CouplerFront", Vector3(6.8, 0.65, 0), Vector3(0.8, 0.20, 0.30), dark_steel, false)
		_add_box(coach, "CouplerRear", Vector3(-6.8, 0.65, 0), Vector3(0.8, 0.20, 0.30), dark_steel, false)

		# Windows along both sides
		for wx: float in [-4.5, -2.7, -0.9, 0.9, 2.7, 4.5]:
			_add_box(coach, "Win_%d" % int(wx * 10), Vector3(wx, 2.25, 0), Vector3(1.15, 0.78, 3.02), glass, false)

		# Animated Doors on Platform side (-Z)
		for dx: float in [-5.6, 5.6]:
			var door := _add_box(coach, "Door_%d" % int(dx * 10), Vector3(dx, 1.85, -1.49), Vector3(1.0, 2.05, 0.08), crimson, false)
			door.set_meta("closed_x", dx)
			_door_nodes.append(door)

		if i == 1:
			_add_box(coach, "TailLight", Vector3(-6.45, 1.8, 0), Vector3(0.10, 0.32, 0.55), _taillight_mat, false)
		_add_bogies(coach, [-4.0, 4.0], dark_steel)
		coaches.append(coach)

	# Ride camera for boarded player
	_ride_cam = Camera3D.new()
	_ride_cam.name = "TrainRideCamera"
	_ride_cam.far = 450.0
	coaches[0].add_child(_ride_cam)
	_ride_cam.position = Vector3(-16.0, 7.0, -14.0)
	_ride_cam.look_at(Vector3(4.0, 2.0, 0.0), Vector3.UP)

func _add_bogies(parent: Node3D, bx_list: Array, mat: Material) -> void:
	for bx: float in bx_list:
		_add_box(parent, "Bogie_%d" % int(bx * 10), Vector3(bx, 0.25, 0), Vector3(2.4, 0.35, 2.1), mat, false)
		for wx_off: float in [-0.75, 0.75]:
			for wz_off: float in [-0.84, 0.84]:
				var w := MeshInstance3D.new()
				var cm := CylinderMesh.new()
				cm.top_radius = 0.34
				cm.bottom_radius = 0.34
				cm.height = 0.14
				w.mesh = cm
				w.rotation.x = PI * 0.5
				w.material_override = mat
				w.position = Vector3(bx + wx_off, 0.14, wz_off)
				w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				parent.add_child(w)
				_wheels.append(w)

func update_train(delta: float, player_pos: Vector3) -> void:
	_process_ai(delta, player_pos)
	_sync_coaches(delta)
	_update_door_animation(delta)

	if boarded_player and is_instance_valid(boarded_player):
		boarded_player.global_position = coaches[0].global_position + Vector3(0, 1.4, 0)
		_ride_cam.look_at(locomotive.global_position + Vector3(0, 2.0, 0), Vector3.UP)

func _process_ai(delta: float, player_pos: Vector3) -> void:
	var lx: float = locomotive.position.x
	var dist_to_station: float = (STATION_STOP_X - lx) * float(direction)

	match current_state:
		TrainState.ACCELERATING:
			current_speed = move_toward(current_speed, CRUISE_SPEED, ACCEL_RATE * delta)
			if current_speed >= CRUISE_SPEED - 0.1:
				_set_state(TrainState.CRUISING)
			if not _stop_served_this_leg and dist_to_station > 0.0 and dist_to_station <= 34.0:
				_set_state(TrainState.BRAKING)
		TrainState.CRUISING:
			current_speed = CRUISE_SPEED
			if not _stop_served_this_leg and dist_to_station > 0.0 and dist_to_station <= 34.0:
				_set_state(TrainState.BRAKING)
		TrainState.BRAKING:
			current_speed = move_toward(current_speed, 0.0, BRAKE_RATE * delta)
			if dist_to_station <= 1.2 or current_speed <= 0.15:
				current_speed = 0.0
				locomotive.position.x = STATION_STOP_X
				_stop_served_this_leg = true
				_station_timer = STATION_WAIT_SEC
				_set_doors_open(true)
				_set_state(TrainState.STOPPED_AT_STATION)
				_play_train_sfx("ui_click", -4.0, 0.65, player_pos)
		TrainState.STOPPED_AT_STATION:
			current_speed = 0.0
			_station_timer -= delta
			if _station_timer <= 0.0:
				_set_doors_open(false)
				_set_state(TrainState.DEPARTING)
				_play_train_sfx("horn_car", -6.0, 0.58, player_pos)
		TrainState.DEPARTING:
			current_speed = move_toward(current_speed, CRUISE_SPEED * 0.7, ACCEL_RATE * delta)
			if absf(locomotive.position.x - STATION_STOP_X) > 22.0:
				_set_state(TrainState.CRUISING)

	locomotive.position.x += float(direction) * current_speed * delta

	# Turnaround at corridor ends without teleporting
	if direction == 1 and locomotive.position.x >= MAX_X:
		locomotive.position.x = MAX_X
		direction = -1
		_stop_served_this_leg = false
		_horn_played_for_crossing = false
		current_speed = 0.0
		_set_state(TrainState.ACCELERATING)
	elif direction == -1 and locomotive.position.x <= MIN_X:
		locomotive.position.x = MIN_X
		direction = 1
		_stop_served_this_leg = false
		_horn_played_for_crossing = false
		current_speed = 0.0
		_set_state(TrainState.ACCELERATING)

	# Horn near crossing
	if not _horn_played_for_crossing and absf(locomotive.position.x) < 95.0 and current_speed > 3.0:
		_horn_played_for_crossing = true
		_play_train_sfx("horn_car", -5.0, 0.55, player_pos)

	# Wheel/track rumble sound when moving near player
	if current_speed > 1.5 and player_pos.distance_to(locomotive.global_position) <= 85.0:
		_rumble_timer += delta
		if _rumble_timer >= 0.45:
			_rumble_timer = 0.0
			_play_train_sfx("footstep", -14.0, 0.55, player_pos)

func _sync_coaches(delta: float) -> void:
	var lx: float = locomotive.position.x
	coaches[0].position = Vector3(lx - 14.8, 0.24, TRACK_Z)
	coaches[1].position = Vector3(lx - 29.6, 0.24, TRACK_Z)
	if delta > 0.0 and current_speed > 0.05:
		var spin := float(direction) * current_speed * delta * 2.2
		for w: Node3D in _wheels:
			w.rotate_z(-spin)

func _update_door_animation(delta: float) -> void:
	for d: Node3D in _door_nodes:
		var base_x: float = float(d.get_meta("closed_x"))
		var target_x: float = base_x + (0.85 if base_x > 0.0 else -0.85) if doors_open else base_x
		d.position.x = move_toward(d.position.x, target_x, 2.5 * delta)

func _set_state(st: TrainState) -> void:
	if current_state != st:
		current_state = st
		train_state_changed.emit(get_state_name())

func _set_doors_open(open_val: bool) -> void:
	if doors_open != open_val:
		doors_open = open_val
		train_doors_changed.emit(doors_open)

func get_state_name() -> String:
	match current_state:
		TrainState.ACCELERATING: return "ACCELERATING"
		TrainState.CRUISING: return "CRUISING"
		TrainState.BRAKING: return "BRAKING"
		TrainState.STOPPED_AT_STATION: return "STOPPED_AT_STATION"
		TrainState.DEPARTING: return "DEPARTING"
	return "UNKNOWN"

func can_player_board(player_pos: Vector3) -> bool:
	if current_state != TrainState.STOPPED_AT_STATION or not doors_open:
		return false
	return player_pos.distance_to(coaches[0].global_position) <= 10.0 or player_pos.distance_to(coaches[1].global_position) <= 10.0

func board_player(player: CharacterBody3D) -> bool:
	if player == null or player.in_vehicle or not can_player_board(player.global_position):
		return false
	boarded_player = player
	player.visible = false
	player.body_collision.disabled = true
	player.set_physics_process(false)
	player.camera_rig.set_physics_process(false)
	player.player_camera.current = false
	_ride_cam.current = true
	return true

func exit_player(safe_platform_pos: Vector3) -> bool:
	if boarded_player == null:
		return false
	if current_state != TrainState.STOPPED_AT_STATION:
		return false
	var p := boarded_player
	boarded_player = null
	_ride_cam.current = false
	p.global_position = safe_platform_pos
	p.velocity = Vector3.ZERO
	p.visible = true
	p.body_collision.disabled = false
	p.set_physics_process(true)
	p.camera_rig.set_physics_process(true)
	p.player_camera.current = true
	return true

func force_unboard_to_platform(safe_platform_pos: Vector3) -> void:
	if boarded_player == null:
		return
	var p := boarded_player
	boarded_player = null
	_ride_cam.current = false
	p.global_position = safe_platform_pos
	p.velocity = Vector3.ZERO
	p.visible = true
	p.body_collision.disabled = false
	p.set_physics_process(true)
	p.camera_rig.set_physics_process(true)
	p.player_camera.current = true

func set_night_mode(is_night: bool) -> void:
	if _headlight_spot:
		_headlight_spot.visible = is_night
	if _headlight_mat:
		_headlight_mat.emission_energy_multiplier = 1.6 if is_night else 0.5

func _play_train_sfx(clip: String, vol_db: float, pitch: float, player_pos: Vector3) -> void:
	if player_pos.distance_to(locomotive.global_position) > 95.0:
		return
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx_3d(clip, locomotive.global_position, vol_db, pitch)

func _add_box(parent: Node3D, bname: String, pos: Vector3, sz: Vector3, mat: Material, with_col: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = bname
	var b := BoxMesh.new()
	b.size = sz
	mi.mesh = b
	mi.material_override = mat
	mi.position = pos
	if not with_col:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	if with_col:
		var sb := StaticBody3D.new()
		sb.name = bname + "_Col"
		sb.position = pos
		var col := CollisionShape3D.new()
		var s := BoxShape3D.new()
		s.size = sz
		col.shape = s
		sb.add_child(col)
		parent.add_child(sb)
	return mi
