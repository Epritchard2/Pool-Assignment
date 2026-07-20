extends Area3D


@export var cue_ball_scene: PackedScene            # drag cue_ball.tscn in here in the inspector
@export var cue_ball_spawn := Vector3(0.0, 1.0, 0.6)  # adjust to a spot above your table's head spot

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("balls"):
		return
	var was_cue_ball := body.is_in_group("cue_ball")
	body.queue_free()
	if was_cue_ball:
		_respawn_cue_ball.call_deferred()

func _respawn_cue_ball() -> void:
	var ball := cue_ball_scene.instantiate()
	ball.position = cue_ball_spawn
	get_tree().current_scene.add_child(ball)
