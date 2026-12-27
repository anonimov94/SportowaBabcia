extends RefCounted
## Attack data. Times are in seconds, distances in metres. "from" and "to" aim the
## right arm as (yaw, pitch) in chest space. Yaw grows to Gienia's left.

const BAG := &"bag"
const CANE := &"cane"

const DATA := {
	BAG: {
		"name": "Torebka",
		"radius": 0.2,
		"light": [
			{"windup": 0.11, "active": 0.13, "recover": 0.2, "damage": 9.0, "push": 1.6, "lunge": 0.25,
				"from": Vector2(-1.5, -0.05), "to": Vector2(0.75, -0.02), "twist": 0.55, "bend": 0.05},
			{"windup": 0.1, "active": 0.13, "recover": 0.21, "damage": 10.0, "push": 1.8, "lunge": 0.25,
				"from": Vector2(1.35, 0.1), "to": Vector2(-0.8, -0.05), "twist": -0.5, "bend": 0.05},
			{"windup": 0.16, "active": 0.13, "recover": 0.32, "damage": 15.0, "push": 4.2, "lunge": 0.3,
				"from": Vector2(-0.35, 2.0), "to": Vector2(0.15, -0.35), "twist": 0.25, "bend": 0.34},
		],
		"heavy": {"windup": 0.34, "active": 0.16, "recover": 0.38, "damage": 26.0, "push": 6.0, "lunge": 0.4,
			"stamina": 22.0, "heavy": true, "spin": true,
			"from": Vector2(-1.7, -0.3), "to": Vector2(0.9, 0.2), "twist": 0.7, "bend": 0.12},
	},
	CANE: {
		"name": "Laska",
		"radius": 0.13,
		"light": [
			{"windup": 0.17, "active": 0.14, "recover": 0.27, "damage": 11.0, "push": 2.6, "lunge": 0.25,
				"from": Vector2(-1.45, 0.25), "to": Vector2(0.8, -0.1), "twist": 0.55, "bend": 0.05},
			{"windup": 0.15, "active": 0.14, "recover": 0.28, "damage": 12.0, "push": 2.6, "lunge": 0.25,
				"from": Vector2(1.3, 0.1), "to": Vector2(-0.8, -0.1), "twist": -0.5, "bend": 0.05},
			{"windup": 0.18, "active": 0.12, "recover": 0.42, "damage": 18.0, "push": 5.0, "lunge": 0.4, "thrust": true,
				"from": Vector2(-0.35, -0.1), "to": Vector2(0.12, 0.0), "twist": 0.5, "bend": 0.12},
		],
		"heavy": {"windup": 0.42, "active": 0.15, "recover": 0.58, "damage": 32.0, "push": 7.0, "lunge": 0.35,
			"stamina": 27.0, "heavy": true,
			"from": Vector2(-0.3, 2.3), "to": Vector2(0.12, -0.45), "twist": 0.3, "bend": 0.42},
	},
}


static func other(weapon: StringName) -> StringName:
	return CANE if weapon == BAG else BAG
