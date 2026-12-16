class_name LaundryLocalization
extends RefCounted

# Turkish is the source language: every tr() key is the Turkish text itself.
# English is registered at runtime from scripts/locale_en.gd, so no import step
# is needed. project.godot keeps "tr" as the fallback locale; otherwise Godot
# would fall back to the English table while Turkish is selected.

const EnglishMessages = preload("res://scripts/locale_en.gd")

static var _english: Translation

static func install() -> void:
	if _english != null:
		return
	_english = Translation.new()
	_english.locale = "en"
	for source in EnglishMessages.MESSAGES:
		_english.add_message(source, EnglishMessages.MESSAGES[source])
	TranslationServer.add_translation(_english)

static func set_language(code: String) -> void:
	install()
	TranslationServer.set_locale(code)

static func language() -> String:
	return "en" if TranslationServer.get_locale().begins_with("en") else "tr"

static func text(message: String) -> String:
	return String(TranslationServer.translate(message))

static func percent(value: int) -> String:
	return "%d%%" % value if language() == "en" else "%%%d" % value
