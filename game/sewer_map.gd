extends Control

const Layout = preload("sewer_layout.gd")
var marker := Vector2.ZERO

func track(point: Vector3) -> void:
	marker = Vector2(point.x,point.z)
	queue_redraw()

func _draw() -> void:
	var unit := minf(size.y / 200, size.x / 126)
	var offset := size/2 + Vector2(15,80)*unit
	draw_rect(Rect2(Vector2.ZERO,size),Color("080e13eb"))
	var font := ThemeDB.fallback_font
	for border in [true,false]:
		var color := Color("b69b6b") if border else Color("27383e")
		var pad := 1.5 if border else 0.0
		for edge in Layout.LINKS:
			draw_line(offset+Layout.ROOMS[edge[0]]*unit,offset+Layout.ROOMS[edge[1]]*unit,color,3*unit+2*pad)
		for id in Layout.ROOMS:
			var p: Vector2 = offset + Layout.ROOMS[id]*unit
			var r := Layout.radius(id)*unit+pad
			draw_rect(Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2),color)
	for id in range(1,16):
		var p: Vector2 = offset + Layout.ROOMS[id]*unit
		draw_string(font,p+Vector2(-6,1)*unit,str(id),HORIZONTAL_ALIGNMENT_CENTER,12*unit,int(unit*4),Color("ffe7b5"))
	draw_circle(offset+marker*unit,unit*1.35,Color("65fff2"))
