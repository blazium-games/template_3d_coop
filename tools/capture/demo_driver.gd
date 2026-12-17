extends Node

# Plays the starter by itself for the README video and checks the rules on the way.
# Run: blazium --path . res://tools/capture/capture.tscn
# It only runs when this scene is played. Opening it in the editor does nothing.
# Set DEMO_NO_CAPTIONS=1 to hide the captions, and DEMO_NO_HUD=1 to also hide the
# deck readout and health bars (used for the clean header frame).

const Rules = preload("res://scripts/rules.gd")
var caption: Label
var failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Rules.picked = ""
	_play.call_deferred()

func _play() -> void:
	# Live on the root so the real scene changes do not free the driver.
	reparent(get_tree().root)
	_add_caption()
	# Give BootGuard its camera check on this scene before swapping.
	await _wait(0.2)
	get_tree().change_scene_to_file("res://scenes/opener.tscn")
	_say("No body picked yet, so the opener sends you to the roster.")
	await _wait(2.0)
	_check(get_tree().current_scene.name == "Follow", "roster shown first")
	_say("Press F to pick the runner.")
	await _wait(1.0)
	_key(KEY_F)
	await _wait(1.0)
	var scene := get_tree().current_scene
	_check(scene.name == "Opener", "back on the opener")
	_check(Rules.picked == "runner", "runner picked")
	if OS.get_environment("DEMO_NO_HUD") == "1":
		scene.get_node("Readout").visible = false
		scene.get_node("Bars").visible = false
	var start_x: float = scene.runner_mark.position.x
	_say("WASD moves the picked body.")
	await _hold("stride_east", 1.0)
	await _hold("stride_south", 0.7)
	await _hold("stride_west", 0.5)
	# End facing the camera so the hits below read well on video.
	await _hold("stride_south", 0.2)
	_check(scene.runner_mark.position.x > start_x + 1.0, "runner moved east")
	_say("Left click (or F) is a host hit on the runner: applied.")
	for i in 6:
		_click()
		await _wait(0.3)
	_check(scene.rules.pool_for("runner") == 50, "six host hits took 30 health")
	_say("Space is a client hit on the anchor: rejected. Only the host writes health.")
	await _wait(0.6)
	for i in 3:
		_key(KEY_SPACE)
		await _wait(0.6)
	_check(scene.rules.pool_for("anchor") == 120, "anchor untouched by client hits")
	_say("Keep hitting the runner until it is down.")
	for i in 10:
		_key(KEY_F)
		await _wait(0.2)
	_check(scene.rules.pool_for("runner") == 0, "runner down")
	await _wait(1.0)
	_say("Escape pauses. Escape again resumes.")
	_key(KEY_ESCAPE)
	await _wait(0.5)
	_check(get_tree().paused, "paused")
	await _wait(1.0)
	_key(KEY_ESCAPE)
	await _wait(0.3)
	_check(not get_tree().paused, "resumed")
	print("DEMO %s failures=%d" % ["PASS" if failures == 0 else "FAIL", failures])
	await _wait(1.0)
	get_tree().quit(failures)

func _add_caption() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	layer.visible = OS.get_environment("DEMO_NO_CAPTIONS") != "1"
	add_child(layer)
	caption = Label.new()
	caption.theme = preload("res://scenes/hub_theme.tres")
	caption.position = Vector2(24, 636)
	caption.size = Vector2(960, 44)
	caption.add_theme_color_override("font_color", Color(1, 0.92, 0.5))
	var plate := StyleBoxFlat.new()
	plate.bg_color = Color(0.137, 0.11, 0.216, 0.85)
	plate.border_color = Color(0.678, 0.255, 0.871)
	plate.border_width_left = 6
	plate.content_margin_left = 14
	plate.content_margin_right = 14
	caption.add_theme_stylebox_override("normal", plate)
	layer.add_child(caption)

func _say(text: String) -> void:
	caption.text = text
	print("DEMO: ", text)

func _check(ok: bool, what: String) -> void:
	print("CHECK %s: %s" % ["ok" if ok else "FAILED", what])
	if not ok:
		failures += 1

func _wait(seconds: float) -> Signal:
	return get_tree().create_timer(seconds, true).timeout

func _key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = down
		Input.parse_input_event(event)

func _click() -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = Vector2(640, 360)
		event.global_position = event.position
		event.pressed = down
		Input.parse_input_event(event)

func _hold(action: String, seconds: float) -> void:
	Input.action_press(action)
	await _wait(seconds)
	Input.action_release(action)
