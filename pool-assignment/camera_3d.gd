extends Camera3D

@export var target_path: NodePath      # drag your cue node here in the Inspector
@export var back_distance := 1.6       # how far behind the cue
@export var height := 0.9              # how far above
@export var smoothing := 8.0

@onready var target: Node3D = get_node(target_path)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	# Behind the cue based on its yaw only (ignore pitch so the view stays level)
	var yaw := target.rotation.y
	var behind := Basis(Vector3.UP, yaw) * Vector3(0, 0, back_distance)
	var desired := target.global_position + behind + Vector3.UP * height
	global_position = global_position.lerp(desired, 1.0 - exp(-smoothing * delta))
	look_at(target.global_position + Vector3.UP * 0.1)
