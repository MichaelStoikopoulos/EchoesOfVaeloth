extends CanvasLayer

var health := ProgressBar.new()
var foe := ProgressBar.new()
var title := Label.new()
var result := Label.new()

func bar(widget: ProgressBar, width: int, height: int, tint: String) -> void:
	add_child(widget)
	widget.size = Vector2(width,height)
	widget.show_percentage = false
	for key in ["background","fill"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("181522") if key == "background" else Color(tint)
		style.set_border_width_all(1)
		style.border_color = Color("a68758")
		widget.add_theme_stylebox_override(key,style)

func _ready() -> void:
	bar(health,275,16,"b82f42")
	bar(foe,80,8,"ec593a")
	health.position = Vector2(32,56)
	add_child(title)
	title.position = Vector2(32,24)
	add_child(result)
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result.set_anchors_preset(Control.PRESET_CENTER_TOP)
	result.position = Vector2(-260,80)
	result.size = Vector2(520,90)
	result.add_theme_font_size_override("font_size",24)
	for label in [title,result]:
		label.add_theme_color_override("font_color",Color("ffe7b5"))
		label.add_theme_constant_override("outline_size",6)

func refresh(hero, enemy, camera: Camera3D) -> void:
	title.text = "DURGAN   /   %d  ·  %d HP" % [hero.hp,hero.maximum]
	health.max_value = hero.maximum
	health.value = hero.hp
	foe.max_value = enemy.maximum
	foe.value = enemy.hp
	foe.position = camera.unproject_position(enemy.position+Vector3.UP*2.15)-Vector2(40,0)
	foe.visible = enemy.hp > 0
	if not hero.hp or not enemy.hp:
		result.text = ("CELLAR CLEARED" if hero.hp else "FALLEN") + "\nR  /  Start to retry"
