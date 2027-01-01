extends Control
## Lightweight GTA-inspired Mission HUD driven by MissionManager signals.

const MissionData := preload("res://scripts/missions/mission_data.gd")
const MissionObjective := preload("res://scripts/missions/mission_objective.gd")

@onready var mission_panel: PanelContainer = $MissionPanel
@onready var title_label: Label = $MissionPanel/Margin/VBox/TitleLabel
@onready var desc_label: Label = $MissionPanel/Margin/VBox/DescLabel
@onready var objective_label: Label = $MissionPanel/Margin/VBox/ObjectiveLabel
@onready var score_label: Label = $MissionPanel/Margin/VBox/ScoreLabel
@onready var banner_panel: PanelContainer = $BannerPanel
@onready var banner_title: Label = $BannerPanel/Margin/VBox/BannerTitle
@onready var banner_body: Label = $BannerPanel/Margin/VBox/BannerBody

var _banner_timer: float = 0.0

func _ready() -> void:
	banner_panel.visible = false
	mission_panel.visible = false
	set_process(false)

func bind_mission_manager(mgr: Node3D) -> void:
	if mgr == null:
		return
	mgr.mission_available.connect(_on_mission_available)
	mgr.mission_started.connect(_on_mission_started)
	mgr.objective_updated.connect(_on_objective_updated)
	mgr.mission_completed.connect(_on_mission_completed)
	mgr.mission_failed.connect(_on_mission_failed)
	mgr.mission_cancelled.connect(_on_mission_cancelled)
	mgr.notification_requested.connect(_show_banner)
	_update_score(mgr.total_score)

func _on_mission_available(mission: MissionData) -> void:
	mission_panel.visible = true
	title_label.text = "AVAILABLE: %s" % mission.title.to_upper()
	desc_label.text = mission.description
	if mission.objectives.size() > 0:
		objective_label.text = "Objective: %s" % mission.objectives[0].description

func _on_mission_started(mission: MissionData) -> void:
	mission_panel.visible = true
	title_label.text = "MISSION: %s" % mission.title.to_upper()
	desc_label.text = mission.description

func _on_objective_updated(mission: MissionData, objective: MissionObjective, obj_index: int, total_objs: int) -> void:
	mission_panel.visible = true
	title_label.text = "MISSION: %s" % mission.title.to_upper()
	desc_label.text = mission.description
	objective_label.text = "Objective (%d/%d): %s [%s]" % [
		obj_index + 1, total_objs, objective.description, objective.get_progress_text()
	]

func _on_mission_completed(mission: MissionData, reward_score: int) -> void:
	mission_panel.visible = true
	title_label.text = "COMPLETED: %s" % mission.title.to_upper()
	desc_label.text = "Reward: +%d Score" % reward_score
	objective_label.text = "All objectives completed!"
	var mgr := get_node_or_null("../../MissionManager")
	if mgr:
		_update_score(mgr.total_score)

func _on_mission_failed(mission: MissionData, reason: String) -> void:
	mission_panel.visible = true
	title_label.text = "FAILED: %s" % mission.title.to_upper()
	desc_label.text = reason
	objective_label.text = "Press [F10] or talk to Deepak to retry."

func _on_mission_cancelled(mission: MissionData) -> void:
	mission_panel.visible = true
	title_label.text = "CANCELLED: %s" % mission.title.to_upper()
	desc_label.text = "Mission cancelled."
	objective_label.text = "Talk to %s to start again." % mission.giver_npc_name

func _update_score(score: int) -> void:
	score_label.text = "Score: %d  |  [F10] Cancel / Restart Mission" % score

func _show_banner(b_title: String, b_body: String, col: Color) -> void:
	banner_title.text = b_title
	banner_title.add_theme_color_override("font_color", col)
	banner_body.text = b_body
	banner_panel.visible = true
	_banner_timer = 3.6
	set_process(true)

func _process(delta: float) -> void:
	_banner_timer -= delta
	if _banner_timer <= 0.0:
		banner_panel.visible = false
		set_process(false)
