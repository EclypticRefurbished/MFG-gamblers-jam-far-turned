class_name Interactable
extends StaticBody3D

signal interaction_completed

@export var anim_player: AnimationPlayer
@export var hold_duration: float = 1.5
@export var animation_name: String = "open"
@export var prompt_text: String = "Hold [Click/E] to Open"
@export var one_shot: bool = true

var current_hold_time: float = 0.0
var is_completed: bool = false

func _ready() -> void:
	if not anim_player:
		anim_player = _find_fallback_anim_player()

	if anim_player and anim_player.has_animation(animation_name):
		anim_player.play(animation_name)
		anim_player.seek(0.0, true)
		anim_player.pause()

func hold_interact(delta: float) -> void:
	if is_completed and one_shot:
		return

	current_hold_time = min(current_hold_time + delta, hold_duration)
	_sync_animation()

	if current_hold_time >= hold_duration:
		is_completed = true
		interaction_completed.emit()

func release_interact(delta: float) -> void:
	if is_completed and one_shot:
		return

	if current_hold_time > 0.0:
		current_hold_time = max(current_hold_time - (delta * 2.0), 0.0)
		_sync_animation()

func _sync_animation() -> void:
	if not anim_player or not anim_player.has_animation(animation_name):
		return

	var progress: float = current_hold_time / hold_duration
	var anim_length: float = anim_player.get_animation(animation_name).length
	anim_player.seek(progress * anim_length, true)

func _find_fallback_anim_player() -> AnimationPlayer:
	# Checks the inherited scene's own root first, then falls back to parent
	var search_root: Node = owner if owner else get_parent()
	if not search_root:
		return null
	return search_root.find_child("AnimationPlayer", true, false) as AnimationPlayer
