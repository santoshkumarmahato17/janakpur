extends Control
## Interactive Graphics, Audio, and Gameplay Settings Menu (Phase 19).

signal back_requested()

@onready var preset_opt: OptionButton = $Panel/Margin/VBox/PresetRow/PresetOption
@onready var scale_slider: HSlider = $Panel/Margin/VBox/ScaleRow/ScaleSlider
@onready var scale_val: Label = $Panel/Margin/VBox/ScaleRow/ScaleVal
@onready var shadow_check: CheckBox = $Panel/Margin/VBox/ToggleRow/ShadowCheck
@onready var fs_check: CheckBox = $Panel/Margin/VBox/ToggleRow/FullscreenCheck
@onready var vsync_check: CheckBox = $Panel/Margin/VBox/ToggleRow/VsyncCheck
@onready var dist_slider: HSlider = $Panel/Margin/VBox/DistRow/DistSlider
@onready var dist_val: Label = $Panel/Margin/VBox/DistRow/DistVal
@onready var master_slider: HSlider = $Panel/Margin/VBox/MasterRow/MasterSlider
@onready var music_slider: HSlider = $Panel/Margin/VBox/MusicRow/MusicSlider
@onready var sfx_slider: HSlider = $Panel/Margin/VBox/SfxRow/SfxSlider
@onready var ambient_slider: HSlider = $Panel/Margin/VBox/AmbientRow/AmbientSlider
@onready var sens_slider: HSlider = $Panel/Margin/VBox/SensRow/SensSlider
@onready var cam_dist_slider: HSlider = $Panel/Margin/VBox/CamDistRow/CamDistSlider
@onready var status_label: Label = $Panel/Margin/VBox/StatusLabel

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	preset_opt.clear()
	preset_opt.add_item("Low")
	preset_opt.add_item("Medium")
	preset_opt.add_item("High")
	sync_from_manager()

func sync_from_manager() -> void:
	preset_opt.selected = SettingsManager.quality_preset
	scale_slider.value = SettingsManager.render_scale
	scale_val.text = "%.0f%%" % (SettingsManager.render_scale * 100.0)
	shadow_check.button_pressed = SettingsManager.shadows_enabled
	fs_check.button_pressed = SettingsManager.fullscreen
	vsync_check.button_pressed = SettingsManager.vsync
	dist_slider.value = SettingsManager.view_distance
	dist_val.text = "%.0fm" % SettingsManager.view_distance
	master_slider.value = SettingsManager.master_volume
	music_slider.value = SettingsManager.music_volume
	sfx_slider.value = SettingsManager.sfx_volume
	ambient_slider.value = SettingsManager.ambient_volume
	sens_slider.value = SettingsManager.mouse_sensitivity * 1000.0
	cam_dist_slider.value = SettingsManager.camera_distance
	status_label.text = ""

func _on_preset_selected(idx: int) -> void:
	SettingsManager.apply_quality_preset(idx)
	sync_from_manager()

func _on_scale_changed(val: float) -> void:
	scale_val.text = "%.0f%%" % (val * 100.0)

func _on_dist_changed(val: float) -> void:
	dist_val.text = "%.0fm" % val

func _on_apply_pressed() -> void:
	SettingsManager.quality_preset = preset_opt.selected
	SettingsManager.render_scale = scale_slider.value
	SettingsManager.shadows_enabled = shadow_check.button_pressed
	SettingsManager.fullscreen = fs_check.button_pressed
	SettingsManager.vsync = vsync_check.button_pressed
	SettingsManager.view_distance = dist_slider.value
	SettingsManager.master_volume = master_slider.value
	SettingsManager.music_volume = music_slider.value
	SettingsManager.sfx_volume = sfx_slider.value
	SettingsManager.ambient_volume = ambient_slider.value
	SettingsManager.mouse_sensitivity = sens_slider.value / 1000.0
	SettingsManager.camera_distance = cam_dist_slider.value
	SettingsManager.save_settings()
	SettingsManager.apply_to_world(get_tree().current_scene)
	status_label.text = "Settings saved and applied."

func _on_back_pressed() -> void:
	visible = false
	back_requested.emit()
