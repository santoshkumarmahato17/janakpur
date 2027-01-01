extends Node3D
## Centralized Janakpur Railway Manager (Phase 26).
## Coordinates RailwayTrack, RailwayStation, RailwayCrossing, and 1 active PassengerTrain.

const TrackScript := preload("res://scripts/railway/railway_track.gd")
const StationScript := preload("res://scripts/railway/railway_station.gd")
const CrossingScript := preload("res://scripts/railway/railway_crossing.gd")
const TrainScript := preload("res://scripts/railway/passenger_train.gd")

var track: Node3D = null
var station: Node3D = null
var crossing: Node3D = null
var train: Node3D = null

var _player: CharacterBody3D = null
var _dn_mgr: Node3D = null
var _w_mgr: Node3D = null
var _last_night: bool = false
var _last_rain: bool = false

func _ready() -> void:
	_player = get_node_or_null("../Player")
	_dn_mgr = get_node_or_null("../DayNightManager")
	_w_mgr = get_node_or_null("../WeatherManager")

	track = TrackScript.new()
	track.name = "RailwayTrack"
	add_child(track)

	station = StationScript.new()
	station.name = "RailwayStation"
	add_child(station)

	crossing = CrossingScript.new()
	crossing.name = "RailwayCrossing"
	add_child(crossing)

	train = TrainScript.new()
	train.name = "PassengerTrain"
	add_child(train)

func _process(delta: float) -> void:
	var p_pos: Vector3 = _player.global_position if _player else Vector3.ZERO
	if train and train.locomotive:
		train.update_train(delta, p_pos)
		if crossing:
			crossing.update_crossing(train.locomotive.global_position, p_pos, delta)

	if _dn_mgr:
		var is_night: bool = _dn_mgr.is_nighttime() if _dn_mgr.has_method("is_nighttime") else false
		if is_night != _last_night:
			_last_night = is_night
			if station:
				station.set_night_mode(is_night)
			if train:
				train.set_night_mode(is_night)
		if station:
			station.update_clock(_dn_mgr.time_of_day_hours)

	if _w_mgr:
		var is_rain: bool = int(_w_mgr.current_weather) >= 2
		if is_rain != _last_rain:
			_last_rain = is_rain
			if track:
				track.set_rain_wetness(is_rain)
			if station:
				station.set_rain_wetness(is_rain)

func is_crossing_closed() -> bool:
	return crossing != null and crossing.is_closed

func get_station_info_text() -> String:
	if train == null:
		return "Janakpur Dham Station: Service Active"
	var st: String = train.get_state_name()
	var dist: float = absf(train.locomotive.position.x - 132.0)
	if st == "STOPPED_AT_STATION":
		return "Janakpur Dham Station: Train AT PLATFORM (Doors Open — Press E near coach to board)"
	return "Janakpur Dham Station: Train %s (%.0fm away)" % [st, dist]

func is_near_station_info(pos: Vector3) -> bool:
	return pos.distance_to(StationScript.INFO_KIOSK_POS) <= 3.5

func can_board_train(pos: Vector3) -> bool:
	return train != null and train.can_player_board(pos)

func is_player_on_train() -> bool:
	return train != null and train.boarded_player != null

func try_board_or_exit(player: CharacterBody3D) -> String:
	if player == null or player.in_vehicle or train == null:
		return ""
	if train.boarded_player == player:
		if train.exit_player(StationScript.PLATFORM_SPAWN_POS):
			return "Exited train at Janakpur Dham Station."
		return "Cannot exit while train is moving!"
	if train.can_player_board(player.global_position):
		if train.board_player(player):
			return "Boarded Janakpur Express! Wait for station stop and press [E] to exit."
	if is_near_station_info(player.global_position):
		return get_station_info_text()
	return ""
