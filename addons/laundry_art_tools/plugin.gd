@tool
extends EditorPlugin

func _enter_tree() -> void:
	add_tool_menu_item("Material Maker", _open_material_maker)
	if ResourceLoader.exists("res://scenes/CareArtPilot.tscn"):
		add_tool_menu_item("Little Laundry · Bakım denemesi", _open_pilot)

func _exit_tree() -> void:
	remove_tool_menu_item("Material Maker")
	remove_tool_menu_item("Little Laundry · Bakım denemesi")

func _open_material_maker() -> void:
	if OS.get_name() == "macOS":
		var app := "/Applications/Material Maker.app"
		var engine_args := PackedStringArray(["--rendering-method", "gl_compatibility", "--rendering-driver", "opengl3"])
		var status_file := OS.get_environment("HOME").path_join("Library/Application Support/LittleLaundryTools/material-maker-status.json")
		if FileAccess.file_exists(status_file):
			var status = JSON.parse_string(FileAccess.get_file_as_string(status_file))
			if status is Dictionary and status.get("usable") == false:
				var dialog := AcceptDialog.new()
				dialog.title = "Material Maker · Kurulum durumu"
				dialog.dialog_text = status.get("reason", "Kurulu uygulama bu bilgisayarda çalışmadı.")
				get_editor_interface().get_base_control().add_child(dialog)
				dialog.confirmed.connect(dialog.queue_free)
				dialog.canceled.connect(dialog.queue_free)
				dialog.popup_centered(Vector2i(480, 160))
				return
			if status is Dictionary:
				app = status.get("application", app)
				engine_args = PackedStringArray(status.get("launch_args", engine_args))
		var launch_args := PackedStringArray(["-a", app, "--args"])
		launch_args.append_array(engine_args)
		if OS.create_process("/usr/bin/open", launch_args) == -1:
			push_warning("Material Maker başlatılamadı; Applications klasörünü kontrol edin.")
	else:
		push_warning("Material Maker bağımsız uygulamasını işletim sisteminizden başlatın.")

func _open_pilot() -> void:
	EditorInterface.play_custom_scene("res://scenes/CareArtPilot.tscn")
