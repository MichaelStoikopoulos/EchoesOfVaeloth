extends Resource

@export_group("Footwork")
@export var acceleration := 31.0
@export var braking := 39.0
@export var turn_speed := 20.0
@export_range(0, 1) var swing_speed_factor := 0.35
@export_group("Melee")
@export_range(1,180) var one_hand_arc := 90.0
@export_range(1,180) var two_hand_arc := 120.0
@export_range(1,180) var enemy_arc := 60.0
@export var combo_timeout := 1.05
@export var tap_buffer := 0.18
@export var knockback := 5.5
@export_group("Shield")
@export var perfect_window := 0.18
@export var parry_stagger := 0.95
@export_range(0, 180) var guard_arc := 145.0
@export_group("Rage")
@export var rage_limit := 100.0
@export var kill_reward := 10.0
@export var block_reward := 3.0
@export var hurt_reward := 2.0
@export var decay_delay := 10.0
@export var decay_rate := 5.0

@export_group("Ranged weapons")
@export var shot_range := 14.0
@export_range(0, 100) var arrow_cost := 8
@export_range(0, 100) var bolt_cost := 10
@export var arrow_speed := 17.0
@export var bolt_speed := 12.0
@export var pool_size := 100.0
@export_group("Kael")
@export var roll_cost := 20.0
@export_range(.1, 1) var roll_time := .38
@export var roll_distance := 2.45
@export var stamina_delay := 1.0
@export var stamina_rate := 20.0
@export_group("Elyndra")
@export var blink_cost := 15.0
@export var blink_distance := 3.2
@export var mana_rate := 2.0
@export var mana_per_hit := 1.0

@export_group("Battle axe")
@export var maul_damage := 39
@export var maul_reach := 2.25
@export var maul_interval := .78
@export var maul_windup := .26
@export_range(0, 1) var damage_through_guard := .5
@export_group("Greatsword")
@export var greatsword_damage := 29
@export var greatsword_reach := 2.2
@export var greatsword_interval := .61
@export var greatsword_windup := .19
@export_group("One-handed sword")
@export var sword_damage := 16
@export var sword_reach := 1.75
@export var sword_interval := .4
@export var sword_windup := .12
@export var mana_per_sword_hit := 5.0

@export_group("Nyssara")
@export var blades_damage := 20
@export var blades_reach := 1.62
@export var blades_interval := .42
@export var blades_windup := .14
@export var shadow_distance := 2.8
@export_range(.1,10) var shadow_cooldown := 1.6
