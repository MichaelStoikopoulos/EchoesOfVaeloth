extends RefCounted

# Map coordinates in metres (world X, Z). IDs above 15 are unnumbered junctions.
const ROOMS := {
	1: Vector2(0,0), 2: Vector2(0,-23), 3: Vector2(23,-23),
	4: Vector2(0,-46), 5: Vector2(-54,-46), 6: Vector2(-54,-23),
	7: Vector2(-54,-69), 8: Vector2(-23,-92), 9: Vector2(23,-92),
	10: Vector2(-23,-115), 11: Vector2(-23,-138), 12: Vector2(0,-138),
	13: Vector2(23,-138), 14: Vector2(-46,-138), 15: Vector2(-23,-161),
	16: Vector2(-23,-46), 17: Vector2(-23,-23), 18: Vector2(-54,-92),
	19: Vector2(0,-92), 20: Vector2(0,-115), 21: Vector2(23,-115),
	22: Vector2(23,0)
}
const LINKS := [
	[1,22],[1,2],[2,3],[2,4],[4,16],[16,5],[5,6],[6,17],[17,16],
	[5,7],[7,18],[18,8],[8,19],[19,9],[19,20],[20,21],[21,9],
	[8,10],[10,11],[11,12],[12,13],[11,14],[11,15]
]

static func radius(id: int) -> float:
	if id in [5,8,11]:
		return 9.0
	if id > 15 or id in [1,3,6,10,14,15]:
		return 6.0
	return 8.0

static func center(id: int) -> Vector3:
	var p: Vector2 = ROOMS[id]
	return Vector3(p.x,0,p.y)
