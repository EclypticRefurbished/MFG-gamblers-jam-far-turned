extends SpotLight3D

@export_group("Target & Smoothing")
@export var target_node: Node3D 
@export var follow_speed: float = 15.0
@export var position_offset: Vector3 = Vector3(0.25, -0.2, -0.1) 

@export_group("Toggle & Sway")
@export var toggle_action: StringName = &"flashlight" 
@export var sway_amount: float = 0.015 
@export var sway_speed: float = 8.0

var is_on: bool = true
var sway_time: float = 0.0

func _ready() -> void:
	
	top_level = true
	
	if target_node:
		global_transform = target_node.global_transform
	
	visible = is_on

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(toggle_action):
		toggle_flashlight()

func _process(delta: float) -> void:
	if not target_node:
		return
	
	
	var target_pos: Vector3 = target_node.global_transform * position_offset
	
	
	sway_time += delta * sway_speed
	var sway_offset := Vector3(
		cos(sway_time * 0.5) * sway_amount,
		sin(sway_time) * sway_amount,
		0.0
	)
	target_pos += target_node.global_basis * sway_offset
	

	var weight: float = 1.0 - exp(-follow_speed * delta)
	global_position = global_position.lerp(target_pos, weight)
	
	
	var target_quat: Quaternion = target_node.global_basis.get_rotation_quaternion()
	var current_quat: Quaternion = global_basis.get_rotation_quaternion()
	global_basis = Basis(current_quat.slerp(target_quat, weight))

func toggle_flashlight() -> void:
	is_on = not is_on
	visible = is_on
	
	
	if has_node("ClickSound"):
		$ClickSound.play()
