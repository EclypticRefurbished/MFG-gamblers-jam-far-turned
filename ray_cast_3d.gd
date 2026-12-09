extends RayCast3D

@export var prompt_label: Label
var current_target: Interactable = null

func _process(delta: float) -> void:
	# Check if looking at an Interactable
	if is_colliding() and get_collider() is Interactable:
		var target = get_collider() as Interactable
		
		# Cancel previous target if player looked away mid-hold
		if current_target and current_target != target:
			current_target.cancel_interact()
			
		current_target = target
		
		if prompt_label and not current_target.is_completed:
			prompt_label.text = current_target.prompt_text
			prompt_label.visible = true

		# Process hold input
		if Input.is_action_pressed("interact"):
			current_target.hold_interact(delta)
		elif Input.is_action_just_released("interact"):
			current_target.cancel_interact()
	else:
		# Reset everything if player stops looking at the object
		if current_target:
			current_target.cancel_interact()
			current_target = null
		if prompt_label:
			prompt_label.visible = false
