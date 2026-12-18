extends SceneTree
# Run from the previous release project against a v10 fixture from the
# context suite. Keep the existing reader, envelope code and v9 backup intact.
const Game = preload("res://scripts/game_state.gd")
const Save = preload("res://scripts/save_data.gd")

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not FileAccess.file_exists(args[0]):
		push_error("Pass the path to an existing v10 context fixture")
		quit(1)
		return
	var directory := "/tmp/ll-order-context-older-" + str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(directory)
	var path := directory.path_join("profile.json")
	var game := Game.new()
	var original := game.order_job_id
	var ok := Save.save_to_disk(game, path) and Save.save_to_disk(game, path)
	var initial_backup := FileAccess.get_file_as_string(path + ".bak")
	var newer := FileAccess.get_file_as_string(args[0])
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(newer)
	file.close()
	ok = ok and not initial_backup.is_empty()
	ok = ok and not Save.load_from_disk(game, path) and game.save_blocked and game.order_job_id == original
	ok = ok and not Save.save_to_disk(game, path) and FileAccess.get_file_as_string(path) == newer
	ok = ok and FileAccess.get_file_as_string(path + ".bak") == initial_backup
	print("v9 reader protects v10 and keeps its backup: ", ok)
	quit(0 if ok else 1)
