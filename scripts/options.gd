extends Control

signal closed

@onready var master_slider: HSlider = %MasterSlider
@onready var sfx_slider: HSlider = %SfxSlider
@onready var mute_check: CheckBox = %MuteCheck
@onready var back_button: Button = %BackButton


func _ready() -> void:
	master_slider.value = Settings.master
	sfx_slider.value = Settings.sfx
	mute_check.button_pressed = Settings.muted

	master_slider.value_changed.connect(_on_master_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	mute_check.toggled.connect(_on_mute_toggled)
	back_button.pressed.connect(_close)
	back_button.grab_focus()


func _on_master_changed(v: float) -> void:
	Settings.master = v
	Settings.apply()


func _on_sfx_changed(v: float) -> void:
	Settings.sfx = v
	Settings.apply()


func _on_mute_toggled(on: bool) -> void:
	Settings.muted = on
	Settings.apply()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()


func _close() -> void:
	Settings.save_settings()
	closed.emit()
	queue_free()
