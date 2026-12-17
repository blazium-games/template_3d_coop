extends Node3D

const Rules = preload("res://scripts/rules.gd")
const DECK_EDGE := 4.5
const STRIDE_RATE := 3.0
const HEAD_HEIGHT := 2.3
const FULL := {"runner": 80, "anchor": 120}
const HUB_THEME := preload("res://scenes/hub_theme.tres")
var rules = Rules.new()
var peer := ENetMultiplayerPeer.new()
var last_note := "F or click: host hit on the runner. Space: client hit on the anchor."
var shake := 0.0

@onready var runner_mark: Node3D = $RunnerMark
@onready var anchor_mark: Node3D = $AnchorMark
@onready var readout: Label = $Readout/Text
@onready var eye: Camera3D = $RigEye
@onready var runner_bar: Control = $Bars/RunnerBar
@onready var anchor_bar: Control = $Bars/AnchorBar

func _ready() -> void:
	if not rules.raid_ready():
		# Changing scene while the tree is still adding this one fails, so wait a frame.
		_go.call_deferred("res://scenes/roster.tscn")
		return
	runner_bar.set_pool(rules.pool_for("runner"), FULL["runner"])
	anchor_bar.set_pool(rules.pool_for("anchor"), FULL["anchor"])
	_show()

func _process(delta: float) -> void:
	# WASD moves the body picked on the roster. A downed body stays where it fell.
	var dir := Input.get_vector("stride_west", "stride_east", "stride_north", "stride_south")
	if rules.pool_for(Rules.picked) <= 0:
		dir = Vector2.ZERO
	var mark := runner_mark if Rules.picked == "runner" else anchor_mark
	mark.stride(dir, delta)
	var other := anchor_mark if mark == runner_mark else runner_mark
	other.stride(Vector2.ZERO, delta)
	mark.position.x = clampf(mark.position.x + dir.x * STRIDE_RATE * delta, -DECK_EDGE, DECK_EDGE)
	mark.position.z = clampf(mark.position.z + dir.y * STRIDE_RATE * delta, -DECK_EDGE, DECK_EDGE)
	_settle_eye(delta)
	_pin(runner_bar, runner_mark)
	_pin(anchor_bar, anchor_mark)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("primary"):
		var hit: String = rules.apply_hit("host", "runner", 5)
		last_note = "Host hit on the runner: %s." % hit
		if hit == "applied":
			_land_hit()
		_show()
	if event.is_action_pressed("leap"):
		var hit: String = rules.apply_hit("client", "anchor", 5)
		last_note = "Client hit on the anchor: %s. Only the host writes health." % hit
		if hit == "rejected":
			_turn_away()
		_show()

func _land_hit() -> void:
	# Applied: health drops, the runner flinches, chips fly, the view shakes a little.
	var left: int = rules.pool_for("runner")
	runner_bar.set_pool(left, FULL["runner"])
	runner_bar.flare(Color(1, 0.3, 0.25))
	runner_mark.flinch()
	_chips(runner_mark.global_position + Vector3(0, 1.2, 0))
	_pop("-5", runner_mark, Color(1, 0.45, 0.4))
	shake = 0.12
	$HitSound.play()
	if left <= 0 and not runner_mark.downed:
		runner_mark.fall()
		_pop("DOWN", runner_mark, Color(1, 0.25, 0.25))
		shake = 0.3
		$DownSound.play()

func _turn_away() -> void:
	# Rejected: health stays, a red ring flashes round the anchor, and a buzz plays.
	anchor_bar.flare(Color(1, 0.2, 0.2))
	anchor_mark.blink(Color(1, 0.2, 0.2))
	_halo(anchor_mark.global_position + Vector3(0, 0.1, 0))
	_pop("REJECTED", anchor_mark, Color(1, 0.35, 0.35))
	$RejectSound.play()

func _pin(bar: Control, mark: Node3D) -> void:
	var spot := eye.unproject_position(mark.global_position + Vector3(0, HEAD_HEIGHT, 0))
	bar.position = spot - Vector2(bar.size.x * 0.5, bar.size.y)

func _settle_eye(delta: float) -> void:
	shake = maxf(shake - delta, 0.0)
	eye.h_offset = randf_range(-1.0, 1.0) * shake
	eye.v_offset = randf_range(-1.0, 1.0) * shake

func _pop(text: String, mark: Node3D, color: Color) -> void:
	# A word that floats up from the head and fades.
	var word := Label.new()
	word.text = text
	word.theme = HUB_THEME
	word.add_theme_color_override("font_color", color)
	word.add_theme_font_size_override("font_size", 48)
	$Bars.add_child(word)
	# Start just right of the body's bar so the word never covers the numbers.
	var start := eye.unproject_position(mark.global_position + Vector3(0, HEAD_HEIGHT, 0))
	start += Vector2(100, -40)
	word.position = start
	var tween := create_tween().set_parallel()
	tween.tween_property(word, "position:y", start.y - 60.0, 0.8).set_ease(Tween.EASE_OUT)
	tween.tween_property(word, "modulate:a", 0.0, 0.8).set_delay(0.3)
	tween.chain().tween_callback(word.queue_free)

func _chips(from: Vector3) -> void:
	# Small tweened cubes instead of particles, so they also show in Movie Maker captures.
	var chip_mesh := BoxMesh.new()
	chip_mesh.size = Vector3.ONE * 0.2
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1, 0.55, 0.3)
	for i in 7:
		var chip := MeshInstance3D.new()
		chip.mesh = chip_mesh
		chip.material_override = mat
		add_child(chip)
		chip.global_position = from
		var away := Vector3(randf_range(-1, 1), randf_range(0.2, 1.2), randf_range(-1, 1)).normalized()
		var tween := create_tween().set_parallel()
		tween.tween_property(chip, "global_position", from + away * 1.1, 0.35).set_ease(Tween.EASE_OUT)
		tween.tween_property(chip, "scale", Vector3.ONE * 0.05, 0.35)
		tween.chain().tween_callback(chip.queue_free)

func _halo(at: Vector3) -> void:
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.75
	torus.outer_radius = 0.9
	ring.mesh = torus
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1, 0.2, 0.2, 0.9)
	ring.material_override = mat
	add_child(ring)
	ring.global_position = at
	var tween := create_tween().set_parallel()
	tween.tween_property(ring, "scale", Vector3.ONE * 1.8, 0.45).from(Vector3.ONE * 0.6)
	tween.tween_property(mat, "albedo_color:a", 0.0, 0.45)
	tween.chain().tween_callback(ring.queue_free)

func _show() -> void:
	var runner_left: int = rules.pool_for("runner")
	var anchor_left: int = rules.pool_for("anchor")
	readout.text = "You picked: %s (WASD moves it)\nRunner %d / 80%s    Anchor %d / 120%s\n%s" % [
		Rules.picked,
		runner_left, " DOWN" if runner_left <= 0 else "",
		anchor_left, " DOWN" if anchor_left <= 0 else "",
		last_note,
	]

func _notification(what: int) -> void:
	# BootGuard pauses the tree on Escape; show a veil while it is paused.
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_UNPAUSED:
		var veil := get_node_or_null("Veil")
		if veil != null:
			veil.visible = what == NOTIFICATION_PAUSED
			$PauseSound.play()

func _go(next_path: String) -> void:
	get_tree().change_scene_to_file(next_path)
