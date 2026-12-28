class_name SurfaceNets
extends RefCounted
## Turns a grid of distances (negative = air) into flat-shaded low-poly soil.
## Each quad belongs to the grid sample its edge starts from. Two meshes that
## split the samples between them therefore join without a visible seam.


## samples: x-fastest array of size dims. own_min/own_max: owned samples (max exclusive).
static func build(samples: PackedFloat32Array, dims: Vector3i, origin: Vector3, cell: float,
		own_min: Vector3i, own_max: Vector3i, skip: Array[AABB] = []) -> Dictionary:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var cache := {}
	var sy := dims.x
	var sz := dims.x * dims.y
	var step := [1, sy, sz]
	var axes := [Vector3i(1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, 0, 1)]
	var lo := own_min.max(Vector3i.ONE)
	var hi := own_max.min(dims - Vector3i.ONE)
	for z in range(lo.z, hi.z):
		for y in range(lo.y, hi.y):
			for x in range(lo.x, hi.x):
				var i := x + y * sy + z * sz
				var here := samples[i] < 0.0
				for a in 3:
					if here == (samples[i + step[a]] < 0.0):
						continue
					var p := Vector3i(x, y, z)
					if _skipped(p, skip):
						continue
					var u: Vector3i = axes[(a + 1) % 3]
					var v: Vector3i = axes[(a + 2) % 3]
					var q := [
						_vertex(samples, dims, p, cache), _vertex(samples, dims, p - u, cache),
						_vertex(samples, dims, p - u - v, cache), _vertex(samples, dims, p - v, cache),
					]
					# Turn the whole quad, never one triangle: bent quads would get holes.
					if not here:
						q.reverse()
					_tri(verts, normals, colors, q[0], q[1], q[2], origin, cell)
					_tri(verts, normals, colors, q[0], q[2], q[3], origin, cell)
	return {"verts": verts, "normals": normals, "colors": colors}


static func to_mesh(data: Dictionary) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if data.verts.is_empty():
		return mesh
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = data.verts
	arrays[Mesh.ARRAY_NORMAL] = data.normals
	arrays[Mesh.ARRAY_COLOR] = data.colors
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


static func _skipped(p: Vector3i, skip: Array[AABB]) -> bool:
	for box in skip:
		if box.has_point(Vector3(p) + Vector3(0.5, 0.5, 0.5)):
			return true
	return false


## Average of the surface crossings on the cell's 12 edges, in grid units.
static func _vertex(s: PackedFloat32Array, dims: Vector3i, c: Vector3i, cache: Dictionary) -> Vector3:
	if cache.has(c):
		return cache[c]
	var d := PackedFloat32Array()
	d.resize(8)
	for k in 8:
		d[k] = s[(c.x + (k & 1)) + (c.y + ((k >> 1) & 1)) * dims.x + (c.z + (k >> 2)) * dims.x * dims.y]
	var sum := Vector3.ZERO
	var n := 0
	for k in 8:
		for b in 3:
			if k & (1 << b):
				continue
			var m := k | (1 << b)
			if (d[k] < 0.0) == (d[m] < 0.0):
				continue
			var t := d[k] / (d[k] - d[m])
			var from := Vector3(k & 1, (k >> 1) & 1, k >> 2)
			var to := Vector3(m & 1, (m >> 1) & 1, m >> 2)
			sum += from.lerp(to, t)
			n += 1
	var out := Vector3(c) + (sum / n if n > 0 else Vector3(0.5, 0.5, 0.5))
	cache[c] = out
	return out


static func _tri(verts: PackedVector3Array, normals: PackedVector3Array, colors: PackedColorArray,
		a: Vector3, b: Vector3, c: Vector3, origin: Vector3, cell: float) -> void:
	var n := (b - a).cross(c - a)
	if n.length_squared() < 1e-10:
		return
	# Godot front faces are clockwise, so the raw cross product points into the soil.
	n = -n.normalized()
	var mid := (a + b + c) / 3.0
	var shade := 0.78 + 0.22 * fposmod(sin(mid.dot(Vector3(12.99, 78.23, 37.72))) * 437.58, 1.0)
	for p: Vector3 in [a, b, c]:
		verts.append(origin + p * cell)
		normals.append(n)
		colors.append(Color(shade, shade, shade))
