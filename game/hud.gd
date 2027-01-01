extends CanvasLayer

const Goblin = preload("../art/goblin.gd")
const PORTRAITS = {
	"Durgan": preload("../art/portraits/DurganV2.png"),
	"Kael": preload("../art/portraits/Human.png"),
	"Nyssara": preload("../art/portraits/DarkElf.png"),
	"Elyndra": preload("../art/portraits/Elf.png")
}
const RESOURCES = {"Durgan": "RAGE", "Kael": "STAMINA", "Elyndra": "MANA", "Nyssara": "STEP"}
const WEAPONS = {"Durgan": "HAMMER + SHIELD", "Kael": "LONGBOW", "Elyndra": "STAFF", "Nyssara": "DAGGERS"}
const SECONDARY = {"Durgan": "BATTLE AXE", "Kael": "GREATSWORD", "Elyndra": "SWORD", "Nyssara": "SHORT SWORDS"}
const TINTS = {"Durgan": "e48a24", "Kael": "88c64c", "Elyndra": "55bdff", "Nyssara": "ff7293"}

var guide := preload("aim_guide.gd").new()
var rows: Array[Panel] = []
var foe_bars: Array[ProgressBar] = []
var result := Label.new()
var hint := Label.new()
const Dungeon = preload("dungeon.gd")
var zone := Label.new()
var prompt := Label.new()
var markers: Array[Label] = []
var current_room: int = -1
var complete := false

func bar(parent: Node, widget: ProgressBar, width: int, height: int, tint: String) -> void:
	parent.add_child(widget)
	widget.show_percentage = false
	for key in ["background","fill"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("181522") if key == "background" else Color(tint)
		style.set_border_width_all(1)
		style.border_color = Color("a68758")
		widget.add_theme_stylebox_override(key,style)
	widget.size = Vector2(width,height)

func draw_lock(slot: Panel) -> void:
	var gold := Color("ceb278")
	slot.draw_arc(Vector2(18,16), 6, PI, TAU, 16, gold, 3, true)
	slot.draw_rect(Rect2(9,16,18,13), gold)
	slot.draw_circle(Vector2(18,22), 2, Color("352526"))

func make_row(primary: bool) -> Panel:
	var row := Panel.new()
	row.size = Vector2(360, 94) if primary else Vector2(268, 74)
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("151318ed")
	frame.border_color = Color("cda562") if primary else Color("85704e")
	frame.set_border_width_all(2 if primary else 1)
	frame.set_corner_radius_all(6)
	row.add_theme_stylebox_override("panel", frame)
	var title := Label.new()
	title.name = "Title"
	title.position = Vector2(96 if primary else 12, 6)
	title.add_theme_color_override("font_color", Color("ffe7b5"))
	title.add_theme_font_size_override("font_size", 17 if primary else 14)
	row.add_child(title)
	var health := ProgressBar.new()
	health.name = "Health"
	bar(row, health, 212 if primary else 244, 13, "b82f42")
	health.position = Vector2(title.position.x, 33 if primary else 28)
	var rage := ProgressBar.new()
	rage.name = "Rage"
	bar(row, rage, int(health.size.x), 9, "e48a24")
	rage.position = health.position + Vector2(0, 17)
	if primary:
		var portrait := TextureRect.new()
		portrait.name = "Portrait"
		portrait.texture = preload("../art/portraits/DurganV2.png")
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.position = Vector2(6, 6)
		portrait.size = Vector2(82, 82)
		var medallion := ShaderMaterial.new()
		medallion.shader = preload("../art/medallion.gdshader")
		portrait.material = medallion
		row.add_child(portrait)
		var equipment := Label.new()
		equipment.name = "Equipment"
		equipment.position = Vector2(96, 65)
		equipment.add_theme_font_size_override("font_size", 13)
		equipment.add_theme_color_override("font_color", Color("ffcb79"))
		row.add_child(equipment)
		var lock := Panel.new()
		lock.position = Vector2(315, 30)
		lock.size = Vector2(36, 36)
		lock.add_theme_stylebox_override("panel", frame)
		lock.tooltip_text = "First spell unlocks at level 10"
		lock.draw.connect(draw_lock.bind(lock))
		row.add_child(lock)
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
		var rage: ProgressBar = row.get_node("Rage")
		var id: String = member.hero_name
		if row.get_meta("hero", "") != id:
			row.set_meta("hero", id)
			rage.get_theme_stylebox("fill").bg_color = Color(TINTS[id])
			if i == 0:
				var portrait: TextureRect = row.get_node("Portrait")
				portrait.texture = PORTRAITS[id]
		rage.max_value = hero.rules.pool_size if hero.uses_energy else hero.rules.rage_limit
		rage.value = hero.energy if hero.uses_energy else hero.rage
		if hero.rogue:
			rage.max_value = hero.rules.shadow_cooldown
			rage.value = rage.max_value-hero.shadow_recovery
		if i == 0:
			var equipment: Label = row.get_node("Equipment")
			equipment.text = "%s %d    %s" % [RESOURCES[id], int(rage.value), SECONDARY[id] if hero.secondary else WEAPONS[id]]
			equipment.add_theme_color_override("font_color", Color(TINTS[id]))
			if hero.rogue:
				var ready := "READY" if hero.shadow_recovery <= 0 else "%.1fs" % hero.shadow_recovery
				equipment.text = "STEP %s    %s" % [ready, SECONDARY[id] if hero.secondary else WEAPONS[id]]
			if hero.ranged:
				equipment.text += "  ·  %d/shot" % hero.shot_cost()
				equipment.add_theme_color_override("font_color",
					Color("ff846a") if hero.energy < hero.shot_cost() else Color(TINTS[id]))
	hint.visible = slots.size() == 1 and current_room == Dungeon.Room.CELLAR
	for i in range(slots.size(), rows.size()):
		rows[i].hide()

func _ready() -> void:
	var shading := ColorRect.new()
	shading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fade := ShaderMaterial.new()
	fade.shader = preload("../art/vignette.gdshader")
	shading.material = fade
	add_child(shading)
	shading.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	style_label(zone, 18)
	zone.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	zone.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	zone.position = Vector2(get_viewport().get_visible_rect().size.x-500,20)
	zone.size.x = 475
	style_label(prompt,20)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.offset_left = -360
	prompt.offset_right = 360
	prompt.offset_top = -76
	add_child(guide)
	guide.hide()
	hint.text = "NEW RUN    1 Durgan    2 Kael    3 Elyndra    4 Nyssara    /    Y\nSWAP   Q / L2     ·     AIM   RMB / R1     ·     ATTACK   LMB / Square"
	hint.position = Vector2(22, 118)
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_constant_override("outline_size", 5)
	hint.add_theme_color_override("font_color", Color("ffe7b5"))
	add_child(hint)
	add_child(result)
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result.set_anchors_preset(Control.PRESET_CENTER_TOP)
	result.offset_left = -260
	result.offset_top = 150
	result.size = Vector2(520,90)
	result.add_theme_font_size_override("font_size",24)
	result.add_theme_color_override("font_color", Color("ffe7b5"))
	result.add_theme_constant_override("outline_size", 6)

func refresh(party: Dictionary, local_slot: int, enemies: Array, camera: Camera3D) -> void:
	show_party(party, local_slot)
	var hero = party[local_slot].hero
	var cleared := true
	for bar_index in range(enemies.size(),foe_bars.size()):
		foe_bars[bar_index].hide()
	for i in enemies.size():
		if i == foe_bars.size():
			var widget := ProgressBar.new()
			bar(self, widget, 80, 8, "ec593a")
			foe_bars.append(widget)
		var enemy = enemies[i]
		var foe := foe_bars[i]
		foe.visible = enemy.hp > 0
		if foe.visible:
			cleared = false
			foe.max_value = enemy.maximum
			foe.value = enemy.hp
			var height := 1.4 if enemy.model is Goblin else 2.15
			var anchor: Vector3 = enemy.position + Vector3.UP*height
			foe.visible = camera.is_position_in_frustum(anchor)
			if foe.visible:
				foe.position = camera.unproject_position(anchor) - Vector2(40,0)
	guide.visible = hero.ranged and (hero.fire_mode or hero.pending) and hero.hp > 0 and hero.evade_left <= 0
	if guide.visible:
		guide.update_line(hero, camera)
	result.text = ""
	if not hero.hp:
		result.text = "FALLEN\nR  /  Start to retry" if current_room in [-1,Dungeon.Room.CELLAR] else "FALLEN\nR  /  Start to return to the Sluice"
	elif complete:
		result.text = "SANCTUARY REACHED\nGreyhaven complete  ·  R / Start for a new run"
	elif cleared and current_room == Dungeon.Room.CELLAR:
		result.text = "CELLAR CLEARED"

func style_label(label: Label, font_size: int) -> void:
	add_child(label)
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_constant_override("outline_size",6)
	label.add_theme_color_override("font_color",Color("ffdf99"))

func route(dungeon: Dungeon, actions: Dictionary, nearby: String, camera: Camera3D, alive: bool) -> void:
	current_room = dungeon.room
	complete = dungeon.finished
	zone.text = "GREYHAVEN   /   " + Dungeon.NAMES[current_room].to_upper()
	if not complete:
		zone.text += "\n" + dungeon.objective()
	prompt.text = dungeon.notice if dungeon.notice_left > 0 and alive else ""
	if nearby:
		prompt.text = "E  /  A     " + nearby
	var viewport := get_viewport().get_visible_rect().size
	for marker in markers:
		marker.hide()
	var index := 0
	for action in actions:
		if markers.size() == index:
			var label := Label.new()
			style_label(label,16)
			markers.append(label)
		var marker := markers[index]
		index += 1
		marker.show()
		marker.text = "◆  " + action
		marker.reset_size()
		marker.modulate = Color("95ffda") if action == nearby else Color.WHITE
		var point := camera.unproject_position(actions[action] + Vector3.UP*1.35)
		marker.position = (point-marker.size*.5).clamp(Vector2(12,120),viewport-marker.size-Vector2(12,90))

func show_benchmark(detailed: bool) -> void:
	hint.visible = true
	hint.text = "%s   ·   %d FPS   ·   %d draws\nF8   Compare     Z   Zoom     R   New run" % [
		"Floodgates" if detailed else "Original", Engine.get_frames_per_second(),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)]
