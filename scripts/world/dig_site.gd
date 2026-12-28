class_name DigSite
extends StaticBody3D
## Soil that really changes shape: every swing carves the baked distances and
## rebuilds only this small mesh.

signal swung(at: Vector3)
signal finished

const REACH := 2.3

var _data: DigData
var _samples: PackedFloat32Array
var _conf: Dictionary
var _done := 0
var _mesh := MeshInstance3D.new()
var _shape := CollisionShape3D.new()
var _rng := RandomNumberGenerator.new()


func setup(id: String, material: Material) -> void:
	name = "Dig_" + id
	_conf = Layout.DIGS[id]
	_data = load("res://assets/world/dig_%s.res" % id)
	_samples = _data.samples.duplicate()
	_rng.seed = hash(id)
	_mesh.material_override = material
	add_child(_mesh)
	add_child(_shape)
	_rebuild()


func is_done() -> bool:
	return _done >= int(_conf.swings)


## The point the claws reach for next.
func focus() -> Vector3:
	return _conf.from.lerp(_conf.to, float(_done) / float(_conf.swings))


func reach() -> float:
	return REACH


func swing() -> void:
	if is_done():
		return
	_done += 1
	var at := focus()
	var wobble := Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-0.4, 0.6), _rng.randf_range(-1, 1)) * 0.14
	_carve(at + wobble, float(_conf.radius) * _rng.randf_range(0.92, 1.08))
	_rebuild()
	swung.emit(at)
	if is_done():
		finished.emit()


func _carve(centre: Vector3, radius: float) -> void:
	var cell := Layout.CELL
	var local := (centre - _data.origin) / cell
	var r := Vector3.ONE * (radius / cell + 2.0)
	# Samples near the border shape the neighbouring baked mesh, so they stay fixed.
	var lo := Vector3i((local - r).floor()).max(Vector3i(3, 3, 3))
	var hi := Vector3i((local + r).ceil()).min(_data.dims - Vector3i(5, 5, 5))
	for z in range(lo.z, hi.z + 1):
		for y in range(lo.y, hi.y + 1):
			for x in range(lo.x, hi.x + 1):
				var p := _data.origin + Vector3(x, y, z) * cell
				var d := p.distance_to(centre) - radius
				if _conf.flat:
					d = maxf(d, focus().y - Layout.FLOOR_DROP - p.y)
				var i := x + y * _data.dims.x + z * _data.dims.x * _data.dims.y
				_samples[i] = minf(_samples[i], d + _rng.randf_range(-0.05, 0.05))


func _rebuild() -> void:
	var built := SurfaceNets.build(_samples, _data.dims, _data.origin, Layout.CELL, _data.own_min, _data.own_max)
	_mesh.mesh = SurfaceNets.to_mesh(built)
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(built.verts)
	_shape.shape = shape
