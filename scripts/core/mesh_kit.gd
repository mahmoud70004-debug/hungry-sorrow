class_name MeshKit
extends RefCounted
## Small flat-shaded props built in code: tubes (roots, bones, limbs), rocks, planks.


static func tube(points: Array, radii: Array, sides: int = 5, squash := Vector2.ONE) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var rings: Array = []
	for i in points.size():
		var dir: Vector3 = (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		var side := dir.cross(Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT).normalized()
		var up := side.cross(dir)
		var ring := []
		for k in sides:
			var a := TAU * k / sides
			ring.append(points[i] + (side * cos(a) * squash.x + up * sin(a) * squash.y) * radii[i])
		rings.append(ring)
	for i in rings.size() - 1:
		for k in sides:
			var m := (k + 1) % sides
			_quad(st, rings[i][k], rings[i][m], rings[i + 1][m], rings[i + 1][k])
	for k in range(1, sides - 1):
		_face(st, rings[0][0], rings[0][k + 1], rings[0][k])
		_face(st, rings[-1][0], rings[-1][k], rings[-1][k + 1])
	st.generate_normals()
	return st.commit()


static func rock(size: Vector3, rng: RandomNumberGenerator) -> ArrayMesh:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 7
	sphere.rings = 3
	sphere.radius = 1.0
	sphere.height = 2.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var moved := {}
	for v in sphere.get_faces():
		var key := v.snappedf(0.01)
		if not moved.has(key):
			moved[key] = v * size * rng.randf_range(0.75, 1.15)
		st.add_vertex(moved[key])
	st.generate_normals()
	return st.commit()


static func instance(mesh: Mesh, material: Material, parent: Node, at := Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = at
	parent.add_child(node)
	return node


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_face(st, a, b, c)
	_face(st, a, c, d)


static func _face(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	for p: Vector3 in [a, b, c]:
		st.add_vertex(p)
