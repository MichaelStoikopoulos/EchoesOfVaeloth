extends MeshInstance3D

# Cut the navigable footprints out of one continuous masonry roof.
# The cuts terminate inside the masonry, hiding the backs of the wall panels.
const Layout = preload("../game/sewer_layout.gd")
const HEIGHT := 4.09
const MARGIN := 48.0
var patches: Array[Rect2] = []

func build(stone: StandardMaterial3D) -> void:
	name = "Roof"
	layers = 4 # Ambient skylight only, outside the lit interior.
	var bounds := Rect2(Layout.ROOMS[1],Vector2.ZERO)
	for center in Layout.ROOMS.values():
		bounds = bounds.expand(center)
	patches.append(bounds.grow(MARGIN))
	for id in Layout.ROOMS:
		var half := Vector2.ONE * Layout.radius(id) * 1.065
		carve(Rect2(Layout.ROOMS[id]-half,half*2))
	for link in Layout.LINKS:
		var a: Vector2 = Layout.ROOMS[link[0]]
		var b: Vector2 = Layout.ROOMS[link[1]]
		carve(Rect2(a,b-a).abs().grow(2.16))

	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Mirror the exterior brickwork from the Passage UV island. Splitting
	# on world grid lines keeps the mortar continuous across patch seams.
	const TILE := 1.95
	const BRICK := Rect2(1204,1516,77,73)
	for patch in patches:
		for i in range(floori(patch.position.x/TILE),ceili(patch.end.x/TILE)):
			for j in range(floori(patch.position.y/TILE),ceili(patch.end.y/TILE)):
				var tile := Rect2(Vector2(i,j)*TILE,Vector2.ONE*TILE)
				var rect := patch.intersection(tile)
				var x := Vector2(rect.size.x,0)
				var z := Vector2(0,rect.size.y)
				for p: Vector2 in [rect.position,rect.position+x,rect.end,rect.position,rect.end,rect.position+z]:
					var uv := (p-tile.position)/TILE
					if i%2:
						uv.x = 1-uv.x
					if j%2:
						uv.y = 1-uv.y
					surface.set_normal(Vector3.UP)
					surface.set_uv((BRICK.position+uv*BRICK.size)/2048.0)
					surface.add_vertex(Vector3(p.x,HEIGHT,p.y))
	surface.generate_tangents()
	mesh = surface.commit()
	material_override = stone

func carve(opening: Rect2) -> void:
	var remaining: Array[Rect2] = []
	for rect in patches:
		if not rect.intersects(opening):
			remaining.append(rect)
			continue
		var cut := rect.intersection(opening)
		# Full-width strips above and below, then the sides of the middle strip.
		for strip in [
			Rect2(rect.position,Vector2(rect.size.x,cut.position.y-rect.position.y)),
			Rect2(rect.position.x,cut.end.y,rect.size.x,rect.end.y-cut.end.y),
			Rect2(rect.position.x,cut.position.y,cut.position.x-rect.position.x,cut.size.y),
			Rect2(cut.end.x,cut.position.y,rect.end.x-cut.end.x,cut.size.y)
		]:
			if strip.has_area():
				remaining.append(strip)
	patches = remaining
