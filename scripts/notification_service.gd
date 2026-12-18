class_name LaundryNotificationService
extends Node

# Mock local notifications. Reminders are planned when the player leaves the
# game and cancelled when they return. Until a device plugin is connected
# (godot-notification-scheduler, singleton "NotificationSchedulerPlugin": create a
# channel, then schedule({notification_id, channel_id, title, content, delay})),
# planned reminders are kept on disk; when the player returns, the ones that
# would have fired are logged for the developer area instead of shown to players.

signal delivered(title: String, body: String)

const EconomyRules = preload("res://scripts/economy_rules.gd")
const MOCK_PATH := "user://mock_notifications.json"
const WASH_READY_ID := 1
const LIVES_FULL_ID := 2

var enabled := true
var persist := true
var pending: Array[Dictionary] = []
var delivered_log: Array[Dictionary] = []

func _ready() -> void:
	if persist:
		_load()

# Replaces all pending reminders with the ones the current game state needs.
func schedule_for_game(game, now: int) -> void:
	cancel_all()
	if not enabled:
		return
	for entry in plan_for(game, now):
		schedule(int(entry.id), str(entry.title), str(entry.body), int(entry.fire_at), now)

func plan_for(game, now: int) -> Array[Dictionary]:
	var plan: Array[Dictionary] = []
	if game.phase == game.PHASE_WASH:
		var finish_times: Array[int] = []
		for job in game.wash_queue.jobs_for_order(game.wash_order_key()):
			if job.status == "running":
				finish_times.append(int(job.finishes_at))
		if not finish_times.is_empty():
			if game.wash_index >= game.active_wash_order().size():
				plan.append({"id": WASH_READY_ID, "title": tr("Çamaşırlar hazır"), "body": tr("Yıkama bitti. Parçaları kurutmaya geçebilirsin."), "fire_at": finish_times.max()})
			else:
				var frees_at: int = game.wash_queue.frees_up_at(now)
				if frees_at > 0:
					plan.append({"id": WASH_READY_ID, "title": tr("Makine boşaldı"), "body": tr("Sıradaki sepeti yıkamaya başlatabilirsin."), "fire_at": frees_at})
	if game.hearts < EconomyRules.MAX_LIVES and game.next_life_at > now:
		var full_at: int = game.next_life_at + (EconomyRules.MAX_LIVES - game.hearts - 1) * EconomyRules.LIFE_REGEN_SECONDS
		plan.append({"id": LIVES_FULL_ID, "title": tr("Canların doldu"), "body": tr("Beş canın hazır; yeni bir siparişe başlayabilirsin."), "fire_at": full_at})
	return plan

func schedule(notification_id: int, title: String, body: String, fire_at: int, now: int) -> void:
	cancel(notification_id)
	if not enabled or fire_at <= now:
		return
	pending.append({"id": notification_id, "title": title, "body": body, "fire_at": fire_at})
	_save()
	print("[Mock notification] in %ds: %s - %s" % [fire_at - now, title, body])

func cancel(notification_id: int) -> void:
	for index in range(pending.size() - 1, -1, -1):
		if int(pending[index].id) == notification_id:
			pending.remove_at(index)
	_save()

func cancel_all() -> void:
	pending.clear()
	_save()

# Called when the player returns: reminders that would have fired are shown,
# the rest are cancelled because the player is already in the game.
func deliver_due(now: int) -> Array[Dictionary]:
	var due: Array[Dictionary] = []
	for entry in pending:
		if int(entry.fire_at) <= now:
			due.append(entry)
	cancel_all()
	for entry in due:
		delivered_log.push_front(entry)
		delivered.emit(str(entry.title), str(entry.body))
	if delivered_log.size() > 10:
		delivered_log.resize(10)
	return due

func _save() -> void:
	if not persist:
		return
	var file := FileAccess.open(MOCK_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(pending))

func _load() -> void:
	pending.clear()
	if not FileAccess.file_exists(MOCK_PATH):
		return
	var file := FileAccess.open(MOCK_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Array:
		return
	for value in parsed:
		if value is Dictionary and value.has("id") and value.has("fire_at"):
			pending.append(value)
