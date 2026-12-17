extends Control

# The health bar over one body's head. The presenter moves it every frame and
# calls set_pool after each hit. Drawn by hand so it stays small and crisp.

const BASE := Color("231c37")
const ACCENT := Color("ad41de")
const FONT := preload("res://assets/font_m5x7/m5x7.ttf")

@export var title := "Runner"
@export var tint := Color(0.3, 0.6, 0.9)
var share := 1.0:
	set(value):
		share = value
		queue_redraw()
var glow := Color(1, 1, 1, 0):
	set(value):
		glow = value
		queue_redraw()
var amount_text := ""

func set_pool(left: int, full: int) -> void:
	amount_text = "DOWN" if left <= 0 else "%d / %d" % [left, full]
	create_tween().tween_property(self, "share", float(left) / float(full), 0.25)

func flare(color: Color) -> void:
	glow = Color(color, 0.9)
	create_tween().tween_property(self, "glow:a", 0.0, 0.45)

func _draw() -> void:
	var frame := Rect2(0, 30, size.x, 14)
	draw_rect(frame.grow(2), BASE)
	draw_rect(Rect2(frame.position, Vector2(frame.size.x * share, frame.size.y)), tint)
	draw_rect(frame.grow(2), glow)
	draw_rect(frame.grow(2), ACCENT, false, 2.0)
	var line := "%s  %s" % [title, amount_text]
	var width := FONT.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
	var spot := Vector2((size.x - width) * 0.5, 22)
	draw_string_outline(FONT, spot, line, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, 6, BASE)
	draw_string(FONT, spot, line, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color.WHITE)
