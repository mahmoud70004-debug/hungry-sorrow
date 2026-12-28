class_name Grave
extends Node3D
## One grave, met from below: planks to break, then the one inside.

signal swung(at: Vector3)
signal opened
signal bitten(left: int)
signal finished

enum Stage { BURIED, PLANKS, BODY, EMPTY }

const REACH := 2.9
const PLANKS := 5
const BITES := 5
const SIZE := Vector3(2.1, 0.55, 0.8)

var stage := Stage.BURIED
var _planks: Array[MeshInstance3D] = []
var _left := 0
var _body := Node3D.new()
var _arm: MeshInstance3D


func setup(wood: Material, cloth: Material, skin: Material) -> void:
	position = Layout.COFFIN
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var half := SIZE * 0.5
	for side: float in [-1.0, 1.0]:
		_box(Vector3(SIZE.x, SIZE.y, 0.06), Vector3(0, 0, side * half.z), wood)
		_box(Vector3(0.06, SIZE.y, SIZE.z), Vector3(side * half.x, 0, 0), wood)
	_box(Vector3(SIZE.x, 0.06, SIZE.z), Vector3(0, half.y, 0), wood)
	for i in PLANKS:
		var width := SIZE.x / PLANKS
		var plank := _box(Vector3(width * 0.94, 0.06, SIZE.z), Vector3(-half.x + width * (i + 0.5), -half.y, 0), wood)
		plank.rotation.y = rng.randf_range(-0.03, 0.03)
		_planks.append(plank)

	add_child(_body)
	_body.position.y = -0.05
	var spine := []
	for x: float in [-0.92, -0.7, -0.35, 0.1, 0.42, 0.56, 0.72, 0.88]:
		spine.append(Vector3(x, sin(x * 5.0) * 0.02, 0))
	MeshKit.instance(MeshKit.tube(spine, [0.09, 0.12, 0.17, 0.2, 0.22, 0.1, 0.15, 0.08], 7, Vector2(1.15, 0.8)), cloth, _body)
	var arm := [Vector3(0, 0, 0), Vector3(-0.05, -0.28, 0.04), Vector3(0.02, -0.56, 0.05), Vector3(0.04, -0.68, 0.06)]
	_arm = MeshKit.instance(MeshKit.tube(arm, [0.06, 0.05, 0.035, 0.05], 5), skin, _body, Vector3(0.28, -0.05, 0.14))
	for f in 4:
		var x := -0.045 + f * 0.03
		var finger := [Vector3(0.04 + x, -0.68, 0.06), Vector3(0.05 + x * 1.5, -0.78, 0.08), Vector3(0.04 + x * 1.6, -0.86 + absf(x) * 0.5, 0.05)]
		MeshKit.instance(MeshKit.tube(finger, [0.014, 0.012, 0.008], 4), skin, _arm)
	_arm.rotation.z = 1.5
	_arm.visible = false


func uncover() -> void:
	stage = Stage.PLANKS
	_left = _planks.size()


func is_done() -> bool:
	return stage == Stage.BURIED or stage == Stage.EMPTY


func focus() -> Vector3:
	return global_position + Vector3(0, -SIZE.y * 0.5, 0)


func reach() -> float:
	return REACH


func swing() -> void:
	match stage:
		Stage.PLANKS:
			_left -= 1
			_drop(_planks[[2, 3, 1, 4, 0][PLANKS - 1 - _left]])
			swung.emit(focus())
			if _left == 0:
				stage = Stage.BODY
				_left = BITES
				_slump()
				opened.emit()
		Stage.BODY:
			_left -= 1
			_body.scale = Vector3(1.0, 1.0 - 0.15 * (BITES - _left), 1.0 - 0.13 * (BITES - _left))
			bitten.emit(_left)
			if _left == 0:
				stage = Stage.EMPTY
				_arm.visible = false
				finished.emit()


func _slump() -> void:
	_arm.visible = true
	var tween := create_tween().set_parallel()
	tween.tween_property(_body, "position:y", -0.2, 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_arm, "rotation:z", 0.0, 1.1).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _drop(plank: MeshInstance3D) -> void:
	var floor_y := Layout.GRAVE_ROOM.y - Layout.FLOOR_DROP + 0.12 - global_position.y
	var side := signf(plank.position.x + 0.01)
	var tween := create_tween().set_parallel()
	tween.tween_property(plank, "position", Vector3(plank.position.x + side * 0.35, floor_y, 0.75 * side), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(plank, "rotation", Vector3(0.2 * side, 0.9 * side, 0.12), 0.55)


func _box(size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return MeshKit.instance(mesh, material, self, at)
