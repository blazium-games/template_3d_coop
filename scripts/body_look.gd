extends Node3D

# How one body looks: a KayKit character with idle, run, hit, and death clips from
# the KayKit Rig_Medium libraries (every adventurer shares that skeleton).
# Only looks live here. Health and the host rule stay in rules.gd.

const MOVES := "res://assets/kaykit_adventurers/Rig_Medium_MovementBasic.glb"
const GENERAL := "res://assets/kaykit_adventurers/Rig_Medium_General.glb"
const LOOPED: PackedStringArray = ["general/Idle_A", "move/Running_A"]

var clips: AnimationPlayer
var facing := 0.0
var downed := false
var blink_mat := StandardMaterial3D.new()

func _ready() -> void:
	var body: Node3D = $Model
	clips = AnimationPlayer.new()
	body.add_child(clips)
	clips.root_node = NodePath("..")
	clips.add_animation_library("move", _library(MOVES))
	clips.add_animation_library("general", _library(GENERAL))
	for clip in LOOPED:
		clips.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	clips.animation_finished.connect(_settle)
	clips.play("general/Idle_A")
	facing = rotation.y
	# One see-through overlay on every mesh, used for the hit and reject blinks.
	blink_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	blink_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blink_mat.albedo_color = Color(1, 1, 1, 0)
	for mesh in body.find_children("*", "MeshInstance3D", true, false):
		mesh.material_overlay = blink_mat

func _library(path: String) -> AnimationLibrary:
	# The library .glb files carry a mannequin mesh too; only the clips are kept.
	var holder: Node = load(path).instantiate()
	var source: AnimationPlayer = holder.find_child("AnimationPlayer", true, false)
	var library: AnimationLibrary = source.get_animation_library("")
	source.remove_animation_library("")
	holder.free()
	return library

func stride(dir: Vector2, delta: float) -> void:
	# Turn toward the way the body walks and pick idle or run.
	if downed or clips.current_animation == "general/Hit_A":
		return
	if dir != Vector2.ZERO:
		facing = atan2(dir.x, dir.y)
	rotation.y = lerp_angle(rotation.y, facing, minf(1.0, delta * 12.0))
	var clip := "move/Running_A" if dir != Vector2.ZERO else "general/Idle_A"
	if clips.current_animation != clip:
		clips.play(clip, 0.15)

func flinch() -> void:
	blink(Color(1, 0.25, 0.2))
	if not downed:
		clips.play("general/Hit_A", 0.05)

func fall() -> void:
	downed = true
	clips.play("general/Death_A", 0.1)

func blink(color: Color) -> void:
	blink_mat.albedo_color = Color(color, 0.7)
	create_tween().tween_property(blink_mat, "albedo_color:a", 0.0, 0.35)

func _settle(clip: StringName) -> void:
	if clip == &"general/Hit_A" and not downed:
		clips.play("general/Idle_A", 0.15)
