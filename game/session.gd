extends Node3D

const Fighter = preload("fighter.gd")
const PARTY_LIMIT := 3
const LOCAL_SLOT := 1

@export_group("Durgan")
@export var player_health := 100
@export var player_speed := 4.6
@export var player_damage := 24
@export var player_reach := 1.94
@export var player_interval := .5
@export var player_windup := .12
@export_group("Sentinel")
@export var enemy_health := 96
@export var enemy_speed := 1.6
@export var enemy_damage := 12
@export var enemy_reach := 1.68
@export var enemy_interval := 1.45
@export var enemy_windup := .39

var party := {}
var enemy := Fighter.new()
@onready var camera: Camera3D = $Camera

func _ready() -> void:
	add_player(LOCAL_SLOT, $LocalInput, Vector3(-1,0,-1), "Durgan")
	enemy.setup(true,enemy_health,enemy_speed,enemy_damage,enemy_reach,enemy_interval,enemy_windup)
	enemy.position = Vector3(-4,0,-4)
	add_child(enemy)
	camera.rotation_degrees = Vector3(-50,45,0)
	camera.position = framing()

func add_player(slot: int, source: Node, spawn: Vector3, hero_name: String) -> void:
	if party.has(slot) or party.size() >= PARTY_LIMIT:
		return
	var hero := Fighter.new()
	hero.setup(false,player_health,player_speed,player_damage,player_reach,player_interval,player_windup)
	hero.position = spawn
	add_child(hero)
	party[slot] = {"hero": hero, "source": source, "hero_name": hero_name}

func framing() -> Vector3:
	var center := Vector3.ZERO
	for player in party.values():
		center += player.hero.position
	return center/party.size() + camera.basis.z*16 + Vector3.UP*1.1

func _physics_process(dt: float) -> void:
	if $LocalInput.restart:
		get_tree().reload_current_scene()
		return
	var living := []
	var nearest := INF
	var direction := Vector2.ZERO
	for player in party.values():
		var hero: Fighter = player.hero
		if hero.hp <= 0:
			continue
		hero.tick(dt,player.source.sample(camera,hero.position),[enemy])
		living.append(hero)
		var offset := hero.position-enemy.position
		if offset.length() < nearest:
			nearest = offset.length()
			direction = Vector2(offset.x,offset.z).normalized()
	if living:
		enemy.tick(dt,{
			"aim":direction,
			"move":direction if nearest > enemy.reach*.76 else Vector2.ZERO,
			"attack":nearest <= enemy.reach*.88
		},living)
	camera.position = camera.position.lerp(framing(),1-exp(-8*dt))
	$HUD.refresh(party, LOCAL_SLOT, enemy, camera)
