extends RigidBody3D
## Cue stick controller.
## WASD = move around the table, arrow keys = aim, hold SPACE to charge, release to strike.

@export var move_speed := 1.5        # meters per second
@export var aim_speed := 1.5         # radians per second
@export var min_pitch := -0.35       # how far the tip can angle down
@export var max_pitch := 0.1         # how far the tip can angle up
@export var max_charge_time := 1.5   # seconds of holding space for full power
@export var max_ball_speed := 9.0    # m/s given to the cue ball at full power (~a hard break)
@export var strike_range := 0.6      # how close the tip must be to the cue ball to hit it
@export var pullback_dist := 0.25    # how far the cue visually pulls back at full charge

var base_position: Vector3
var yaw := 0.0
var pitch := 0.0
var charge := 0.0
var charging := false

@onready var tip: Marker3D = $Tip

func _ready() -> void:
	freeze = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	base_position = global_position
	yaw = rotation.y
	pitch = rotation.x

func _physics_process(delta: float) -> void:
	_move(delta)
	_aim(delta)
	_charge_and_strike(delta)
	_apply_transform()

func _move(delta: float) -> void:
	var input := Vector3.ZERO
	if Input.is_action_pressed("move_forward"):
		input.z -= 1.0
	if Input.is_action_pressed("move_back"):
		input.z += 1.0
	if Input.is_action_pressed("move_left"):
		input.x -= 1.0
	if Input.is_action_pressed("move_right"):
		input.x += 1.0
	if input == Vector3.ZERO:
		return
	# Move relative to the direction the cue is aiming, but stay flat.
	# Y never changes, so the cue keeps hovering at whatever height you place it at.
	var flat_basis := Basis(Vector3.UP, yaw)
	var dir := (flat_basis * input).normalized()
	base_position += dir * move_speed * delta

func _aim(delta: float) -> void:
	if Input.is_action_pressed("aim_left"):
		yaw += aim_speed * delta
	if Input.is_action_pressed("aim_right"):
		yaw -= aim_speed * delta
	if Input.is_action_pressed("aim_up"):
		pitch = clampf(pitch - aim_speed * delta, min_pitch, max_pitch)
	if Input.is_action_pressed("aim_down"):
		pitch = clampf(pitch + aim_speed * delta, min_pitch, max_pitch)

func _charge_and_strike(delta: float) -> void:
	if Input.is_action_pressed("strike"):
		charging = true
		charge = minf(charge + delta, max_charge_time)
	elif charging:
		_strike()
		charging = false
		charge = 0.0

func _strike() -> void:
	var cue_ball := get_tree().get_first_node_in_group("cue_ball") as RigidBody3D
	if cue_ball == null:
		return
	if tip.global_position.distance_to(cue_ball.global_position) > strike_range:
		return
	var power := charge / max_charge_time           # 0..1
	var speed := power * max_ball_speed             # capped at a realistic maximum
	var forward := -global_transform.basis.z        # direction the cue is pointing
	cue_ball.apply_central_impulse(forward * speed * cue_ball.mass)

func _apply_transform() -> void:
	# Pull the cue back visually while charging.
	var pull := pullback_dist * (charge / max_charge_time)
	rotation = Vector3(pitch, yaw, 0.0)
	global_position = base_position + global_transform.basis.z * pull
