class_name BxPunches
extends RefCounted
## The punch library. Values are data, not code: tune here.

const PUNCHES := {
	"jab": {
		"id": "jab", "display_name": "Jab", "hand": 0, "target": 0,
		"startup": 0.08, "active": 0.05, "recovery": 0.16, "reach": 1.28, "arc_deg": 12.0,
		"stamina_cost": 2.0, "damage": 4.0, "guard_damage": 0.5, "knockback": 0.12,
		"hitstun": 0.10, "counter_window": 0.18, "counter_vuln": 0.85, "can_combo": true,
	},
	"straight": {
		"id": "straight", "display_name": "Straight", "hand": 1, "target": 0,
		"startup": 0.14, "active": 0.06, "recovery": 0.26, "reach": 1.42, "arc_deg": 8.0,
		"stamina_cost": 4.0, "damage": 9.0, "guard_damage": 1.5, "knockback": 0.35,
		"hitstun": 0.16, "counter_window": 0.22, "counter_vuln": 1.15, "can_combo": true,
	},
	"hook_l": {
		"id": "hook_l", "display_name": "Left Hook", "hand": 0, "target": 0,
		"startup": 0.16, "active": 0.07, "recovery": 0.30, "reach": 1.12, "arc_deg": 42.0,
		"stamina_cost": 6.0, "damage": 12.0, "guard_damage": 2.5, "knockback": 0.30,
		"hitstun": 0.20, "counter_window": 0.14, "counter_vuln": 1.25, "can_combo": true,
	},
	"hook_r": {
		"id": "hook_r", "display_name": "Right Hook", "hand": 1, "target": 0,
		"startup": 0.18, "active": 0.07, "recovery": 0.32, "reach": 1.14, "arc_deg": 42.0,
		"stamina_cost": 7.0, "damage": 14.0, "guard_damage": 2.8, "knockback": 0.36,
		"hitstun": 0.22, "counter_window": 0.12, "counter_vuln": 1.35, "can_combo": true,
	},
	"uppercut_l": {
		"id": "uppercut_l", "display_name": "Left Uppercut", "hand": 0, "target": 0,
		"startup": 0.20, "active": 0.06, "recovery": 0.36, "reach": 0.98, "arc_deg": 20.0,
		"stamina_cost": 8.0, "damage": 15.0, "guard_damage": 3.0, "knockback": 0.22,
		"hitstun": 0.26, "counter_window": 0.10, "counter_vuln": 1.45, "can_combo": false,
	},
	"uppercut_r": {
		"id": "uppercut_r", "display_name": "Right Uppercut", "hand": 1, "target": 0,
		"startup": 0.22, "active": 0.06, "recovery": 0.38, "reach": 1.00, "arc_deg": 20.0,
		"stamina_cost": 9.0, "damage": 17.0, "guard_damage": 3.2, "knockback": 0.26,
		"hitstun": 0.28, "counter_window": 0.08, "counter_vuln": 1.55, "can_combo": false,
	},
	"body_l": {
		"id": "body_l", "display_name": "Left Body Shot", "hand": 0, "target": 1,
		"startup": 0.13, "active": 0.06, "recovery": 0.24, "reach": 0.95, "arc_deg": 18.0,
		"stamina_cost": 5.0, "damage": 8.0, "guard_damage": 1.0, "knockback": 0.15,
		"hitstun": 0.15, "counter_window": 0.16, "counter_vuln": 1.10, "can_combo": true, "body_blend": 1.0,
	},
	"body_r": {
		"id": "body_r", "display_name": "Right Body Shot", "hand": 1, "target": 1,
		"startup": 0.15, "active": 0.06, "recovery": 0.26, "reach": 0.96, "arc_deg": 18.0,
		"stamina_cost": 6.0, "damage": 9.0, "guard_damage": 1.2, "knockback": 0.18,
		"hitstun": 0.16, "counter_window": 0.14, "counter_vuln": 1.20, "can_combo": true, "body_blend": 1.0,
	},
}

const ORDER := ["jab", "straight", "hook_l", "hook_r", "uppercut_l", "uppercut_r", "body_l", "body_r"]


static func get_punch(id: String) -> Dictionary:
	return PUNCHES.get(id, PUNCHES["jab"])


static func all_ids() -> Array:
	return ORDER.duplicate()
