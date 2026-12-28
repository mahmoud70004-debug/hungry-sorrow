class_name Layout
extends RefCounted
## The shape of the underground: one place for every position in the level.
## After changing it, run scripts/bake/bake_world.gd again.

const CELL := 0.3
const FLOOR_DROP := 0.65

const BURROW := Vector3(0, 0, 0)
const START := Vector3(-0.8, 0.0, 0.6)
const ALCOVE := Vector3(12.0, 0.0, -6.3)
const GRAVE_ROOM := Vector3(-5.6, 2.4, -14.4)
const COFFIN := Vector3(-5.6, 4.62, -14.4)

## Each tunnel: from, to, radius.
const TUNNELS := [
	[Vector3(1.6, 0.0, -0.9), Vector3(5.0, -0.1, -3.2), 0.95],
	[Vector3(5.0, -0.1, -3.2), Vector3(7.5, 0.1, -7.0), 0.92],
	[Vector3(7.5, 0.1, -7.0), Vector3(6.5, 0.3, -11.0), 0.95],
	[Vector3(7.5, 0.1, -7.0), Vector3(11.0, 0.0, -6.5), 0.88],
	[Vector3(3.4, 0.6, -13.6), Vector3(0.0, 1.3, -15.5), 0.86],
	[Vector3(0.0, 1.3, -15.5), Vector3(-3.6, 2.2, -15.0), 0.9],
]

## Each room: centre, radii.
const ROOMS := [
	[BURROW, Vector3(2.9, 1.5, 2.5)],
	[ALCOVE, Vector3(1.8, 1.3, 1.6)],
	[GRAVE_ROOM, Vector3(2.2, 1.3, 1.9)],
]

## Soil the player can dig: carve steps as [centre, radius], one per swing.
## "flat" keeps a walkable floor in the carved part.
const DIGS := {
	"wall": {
		"from": Vector3(6.3, 0.3, -11.3), "to": Vector3(3.5, 0.6, -13.5),
		"radius": 0.9, "swings": 11, "flat": true,
		"box_min": Vector3(1.6, -1.8, -15.6), "box_max": Vector3(8.4, 2.6, -9.2),
	},
	"grave": {
		"from": Vector3(-5.6, 3.35, -14.4), "to": Vector3(-5.6, 4.35, -14.4),
		"radius": 0.85, "swings": 7, "flat": false,
		"box_min": Vector3(-8.2, 2.6, -16.4), "box_max": Vector3(-3.0, 6.4, -12.4),
	},
}
