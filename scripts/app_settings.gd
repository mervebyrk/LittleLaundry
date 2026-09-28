class_name LaundryAppSettings
extends RefCounted

# Device preferences live apart from game progress, so they survive any save
# format change and never travel with a progress backup.

const SETTINGS_PATH := "user://settings.cfg"
const LANGUAGES: Array[String] = ["tr", "en"]

var path := SETTINGS_PATH
var language := "tr"
var sound_enabled := true
var haptics_enabled := true
var reduced_motion := false
var notifications_enabled := true
# Developer-area boosts; only applied in debug builds.
var dev_fast_wash := false
var dev_skip_ads := false
var dev_infinite_lives := false
var dev_infinite_stock := false
# The floating DEV button can be hidden without touching the developer tools.
var dev_button_hidden := false

static func system_language() -> String:
	return "tr" if OS.get_locale_language() == "tr" else "en"

func load_from_disk() -> void:
	language = system_language()
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return
	var saved_language := str(config.get_value("general", "language", language))
	if saved_language in LANGUAGES:
		language = saved_language
	sound_enabled = bool(config.get_value("feedback", "sound", sound_enabled))
	haptics_enabled = bool(config.get_value("feedback", "haptics", haptics_enabled))
	reduced_motion = bool(config.get_value("visual", "reduced_motion", reduced_motion))
	notifications_enabled = bool(config.get_value("notifications", "enabled", notifications_enabled))
	dev_fast_wash = bool(config.get_value("dev", "fast_wash", dev_fast_wash))
	dev_skip_ads = bool(config.get_value("dev", "skip_ads", dev_skip_ads))
	dev_infinite_lives = bool(config.get_value("dev", "infinite_lives", dev_infinite_lives))
	dev_infinite_stock = bool(config.get_value("dev", "infinite_stock", dev_infinite_stock))
	dev_button_hidden = bool(config.get_value("dev", "button_hidden", dev_button_hidden))

func save_to_disk() -> bool:
	var config := ConfigFile.new()
	config.set_value("general", "language", language)
	config.set_value("feedback", "sound", sound_enabled)
	config.set_value("feedback", "haptics", haptics_enabled)
	config.set_value("visual", "reduced_motion", reduced_motion)
	config.set_value("notifications", "enabled", notifications_enabled)
	config.set_value("dev", "fast_wash", dev_fast_wash)
	config.set_value("dev", "skip_ads", dev_skip_ads)
	config.set_value("dev", "infinite_lives", dev_infinite_lives)
	config.set_value("dev", "infinite_stock", dev_infinite_stock)
	config.set_value("dev", "button_hidden", dev_button_hidden)
	return config.save(path) == OK
