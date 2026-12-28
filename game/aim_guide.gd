extends Node2D

const Shot = preload("shot.gd")
const OUTLINE := Color("111923cd")
var start: Vector2
var end: Vector2
var color: Color
var on_target := false

func update_line(hero: CharacterBody3D, camera: Camera3D) -> void:
	var origin := Shot.origin_for(hero)
	var direction := Vector3.FORWARD.rotated(Vector3.UP, hero.strike_yaw)
	var limit: Vector3 = origin + direction * hero.rules.shot_range
	var hit := Shot.trace(hero.get_world_3d(), origin, limit)
	start = camera.unproject_position(origin)
	end = camera.unproject_position(hit.get("position", limit))
	on_target = not hit.is_empty() and Shot.is_enemy(hit.collider)
	color = Color("77e8ff") if hero.mage else Color("ffdb84")
	queue_redraw()

func _draw() -> void:
	var direction := start.direction_to(end)
	var length := start.distance_to(end)
	var from := start + direction * minf(length*.48, 28)
	var to := end - direction * minf(length*.12, 6)
	draw_line(from, to, OUTLINE, 4, true)
	draw_line(from, to, color, 2, true)
	if on_target:
		var diamond := PackedVector2Array([end+Vector2.UP*8, end+Vector2.RIGHT*6,
			end+Vector2.DOWN*8, end+Vector2.LEFT*6, end+Vector2.UP*8])
		draw_polyline(diamond, OUTLINE, 5, true)
		draw_polyline(diamond, color, 2, true)
		draw_circle(end, 2, color)
	else:
		draw_circle(end, 4, OUTLINE)
		draw_circle(end, 2.5, color)
