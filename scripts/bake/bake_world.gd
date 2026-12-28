extends SceneTree
## Bakes the level from Layout. Run:
##   tools/godot.sh --path . --script res://scripts/bake/bake_world.gd

const OUT := "res://assets/world/"
const WORLD_MIN := Vector3(-9.6, -3.0, -18.0)
const WORLD_MAX := Vector3(15.0, 6.9, 4.2)

var _coarse := FastNoiseLite.new()
var _fine := FastNoiseLite.new()


func _init() -> void:
	_coarse.seed = 41
	_coarse.frequency = 0.32
	_coarse.fractal_octaves = 1
	_fine.seed = 7
	_fine.frequency = 1.1
	_fine.fractal_octaves = 1

	var cell := Layout.CELL
	var dims := Vector3i(((WORLD_MAX - WORLD_MIN) / cell).round())
	var samples := PackedFloat32Array()
	samples.resize(dims.x * dims.y * dims.z)
	var i := 0
	for z in dims.z:
		for y in dims.y:
			for x in dims.x:
				samples[i] = _soil(WORLD_MIN + Vector3(x, y, z) * cell)
				i += 1

	var skip: Array[AABB] = []
	for id: String in Layout.DIGS:
		var dig: Dictionary = Layout.DIGS[id]
		var lo := Vector3i(((dig.box_min - WORLD_MIN) / cell).round())
		var hi := Vector3i(((dig.box_max - WORLD_MIN) / cell).round())
		skip.append(AABB(lo, hi - lo))
		_save(_cut(samples, dims, lo, hi), OUT + "dig_%s.res" % id)

	var data := SurfaceNets.build(samples, dims, WORLD_MIN, cell, Vector3i.ONE, dims - Vector3i.ONE, skip)
	_save(SurfaceNets.to_mesh(data), OUT + "soil.res")
	print("Baked ", data.verts.size() / 3, " triangles from ", samples.size(), " samples")
	quit()


## Copies the box plus one sample on every side, which the border quads need.
func _cut(samples: PackedFloat32Array, dims: Vector3i, lo: Vector3i, hi: Vector3i) -> DigData:
	var out := DigData.new()
	var from := lo - Vector3i.ONE
	out.dims = hi - lo + Vector3i(3, 3, 3)
	out.origin = WORLD_MIN + Vector3(from) * Layout.CELL
	out.own_min = Vector3i.ONE
	out.own_max = Vector3i.ONE + hi - lo
	for z in out.dims.z:
		for y in out.dims.y:
			for x in out.dims.x:
				var p := from + Vector3i(x, y, z)
				out.samples.append(samples[p.x + p.y * dims.x + p.z * dims.x * dims.y])
	return out


func _save(res: Resource, path: String) -> void:
	var err := ResourceSaver.save(res, path, ResourceSaver.FLAG_COMPRESS)
	if err != OK:
		push_error("Cannot save %s: %s" % [path, error_string(err)])


## Distance to the nearest open space; negative inside it.
func _soil(p: Vector3) -> float:
	var d := 1000.0
	for t: Array in Layout.TUNNELS:
		var ab: Vector3 = t[1] - t[0]
		var c: Vector3 = t[0] + ab * clampf((p - t[0]).dot(ab) / ab.length_squared(), 0.0, 1.0)
		d = _smooth_min(d, maxf(p.distance_to(c) - t[2], c.y - Layout.FLOOR_DROP - p.y))
	for r: Array in Layout.ROOMS:
		var q: Vector3 = (p - r[0]) / r[1]
		var e := (q.length() - 1.0) * minf(r[1].x, minf(r[1].y, r[1].z))
		d = _smooth_min(d, maxf(e, r[0].y - Layout.FLOOR_DROP - p.y))
	return d + _coarse.get_noise_3dv(p) * 0.22 + _fine.get_noise_3dv(p) * 0.12


func _smooth_min(a: float, b: float) -> float:
	var h := maxf(0.35 - absf(a - b), 0.0) / 0.35
	return minf(a, b) - h * h * 0.35 * 0.25
