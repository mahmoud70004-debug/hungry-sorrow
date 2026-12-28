class_name Player
extends CharacterBody3D
## The creature. It crawls low, never shows its body, and only moves and looks.

const SPEED := 1.9
const ACCEL := 9.0
const GRAVITY := 9.0
const EYE := 0.28
const PITCH_LIMIT := 1.5

## Set by the controls each frame: x = right, y = forward.
var move_input := Vector2.ZERO
var frozen := false

var camera := Camera3D.new()
var _stride := 0.0
var _shake := 0.0
var _pitch := 0.0

signal stepped


func _ready() -> void:
	var sphere := SphereShape3D.new()
	sphere.radius = 0.4
	var shape := CollisionShape3D.new()
	shape.shape = sphere
	add_child(shape)
	floor_max_angle = deg_to_rad(62)
	floor_snap_length = 0.35
	camera.position.y = EYE
	camera.fov = 72.0
	camera.near = 0.04
	camera.far = 40.0
	add_child(camera)
	camera.make_current()


func look(delta: Vector2) -> void:
	if frozen:
		return
	rotation.y -= delta.x
	_pitch = clampf(_pitch - delta.y, -PITCH_LIMIT, PITCH_LIMIT)


func shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


func _physics_process(delta: float) -> void:
	var wish := Vector3.ZERO
	if not frozen:
		var input := move_input.limit_length(1.0)
		wish = global_basis * Vector3(input.x, 0, -input.y) * SPEED
	velocity.x = move_toward(velocity.x, wish.x, ACCEL * delta)
	velocity.z = move_toward(velocity.z, wish.z, ACCEL * delta)
	velocity.y = 0.0 if is_on_floor() else velocity.y - GRAVITY * delta
	move_and_slide()

	# Crawling is uneven: the body drops onto one side, then the other.
	var speed := Vector2(velocity.x, velocity.z).length()
	var before := _stride
	_stride += speed * delta * 2.1
	if int(before / PI) != int(_stride / PI):
		stepped.emit()
	_shake = move_toward(_shake, 0.0, delta * 1.6)
	var weight := clampf(speed / SPEED, 0.0, 1.0)
	var jitter := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake * 0.06
	camera.position = Vector3(cos(_stride) * 0.035 * weight, EYE - absf(sin(_stride)) * 0.06 * weight, 0) + jitter
	camera.rotation = Vector3(_pitch + jitter.y, jitter.x, cos(_stride) * 0.025 * weight)
