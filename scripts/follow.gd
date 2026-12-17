extends Node2D

const Rules = preload("res://scripts/rules.gd")
var rules = Rules.new()
var leaving := false

func _ready() -> void:
	$SheetLens.make_current()

func _unhandled_input(event: InputEvent) -> void:
	var kind := ""
	if event.is_action_pressed("primary"):
		kind = "runner"
	elif event.is_action_pressed("leap"):
		kind = "anchor"
	if kind == "" or leaving or not rules.take_roster(kind):
		return
	if rules.pool_for(kind) <= 0:
		rules.revive(kind)
	leaving = true
	_confirm(kind)

func _confirm(kind: String) -> void:
	# A short pop on the picked card and a confirm tone, then on to the deck.
	var card: Control = $RunnerPick if kind == "runner" else $AnchorPick
	$PickSound.play()
	var tween := create_tween()
	tween.tween_property(card, "scale", Vector2.ONE * 1.06, 0.12)
	tween.tween_property(card, "scale", Vector2.ONE, 0.12)
	tween.tween_interval(0.1)
	tween.tween_callback(get_tree().change_scene_to_file.bind("res://scenes/opener.tscn"))
