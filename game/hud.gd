extends CanvasLayer

var rows: Array[Panel] = []
var foe := ProgressBar.new()
var result := Label.new()

func bar(parent: Node, widget: ProgressBar, width: int, height: int, tint: String) -> void:
	parent.add_child(widget)
	widget.size = Vector2(width,height)
	widget.show_percentage = false
	for key in ["background","fill"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("181522") if key == "background" else Color(tint)
		style.set_border_width_all(1)
		style.border_color = Color("a68758")
		widget.add_theme_stylebox_override(key,style)

func make_row(primary: bool) -> Panel:
	var row := Panel.new()
	row.size = Vector2(280, 62) if primary else Vector2(230, 52)
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("151318ed")
	frame.border_color = Color("cda562") if primary else Color("85704e")
	frame.set_border_width_all(2 if primary else 1)
	frame.set_corner_radius_all(6)
	row.add_theme_stylebox_override("panel", frame)
	var title := Label.new()
	title.name = "Title"
	title.position = Vector2(12, 6)
	title.add_theme_color_override("font_color", Color("ffe7b5"))
	title.add_theme_font_size_override("font_size", 17 if primary else 14)
	row.add_child(title)
	var health := ProgressBar.new()
	health.name = "Health"
	bar(row, health, int(row.size.x) - 24, 15 if primary else 11, "b82f42")
	health.position = Vector2(12, 35 if primary else 29)
	add_child(row)
	return row

func show_party(party: Dictionary, local_slot: int) -> void:
	var slots := party.keys()
	slots.erase(local_slot)
	slots.sort()
	slots.push_front(local_slot)
	var y := 18.0
	for i in slots.size():
		if i == rows.size():
			rows.append(make_row(i == 0))
		var row := rows[i]
		row.show()
		row.position = Vector2(18, y)
		y += row.size.y + 6
		var member = party[slots[i]]
		var hero = member.hero
		row.get_node("Title").text = "%s   %d / %d HP" % [member.hero_name.to_upper(), hero.hp, hero.maximum]
		var health: ProgressBar = row.get_node("Health")
		health.max_value = hero.maximum
		health.value = hero.hp
	for i in range(slots.size(), rows.size()):
		rows[i].hide()

func _ready() -> void:
	bar(self, foe, 80, 8, "ec593a")
	add_child(result)
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result.set_anchors_preset(Control.PRESET_CENTER_TOP)
	result.position = Vector2(-260,80)
	result.size = Vector2(520,90)
	result.add_theme_font_size_override("font_size",24)
	result.add_theme_color_override("font_color", Color("ffe7b5"))
	result.add_theme_constant_override("outline_size", 6)

func refresh(party: Dictionary, local_slot: int, enemy, camera: Camera3D) -> void:
	show_party(party, local_slot)
	var hero = party[local_slot].hero
	foe.max_value = enemy.maximum
	foe.value = enemy.hp
	foe.position = camera.unproject_position(enemy.position+Vector3.UP*2.15)-Vector2(40,0)
	foe.visible = enemy.hp > 0
	if not hero.hp or not enemy.hp:
		result.text = ("CELLAR CLEARED" if hero.hp else "FALLEN") + "\nR  /  Start to retry"
