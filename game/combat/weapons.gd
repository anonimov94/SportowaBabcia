extends RefCounted
## Attack data. Times are in seconds, distances in metres. "from" and "to" aim the
## right arm as (yaw, pitch) in chest space. Yaw grows to Gienia's left.
## Optional: "cost" of a light blow, "refund" of stamina for a hit, "stun" in seconds,
## "fells" knocks light enemies down, "breaks" goes through a shield.

const BAG := &"bag"
const CANE := &"cane"
const BEATER := &"beater"
const PIN := &"pin"
const UMBRELLA := &"umbrella"
const POTATOES := &"potatoes"

const DATA := {
	BAG: {
		"name": "Torebka",
		"rule": "Szybka seria. W środku klucze, cukierki i pół cegły.",
		"sound": &"whoosh_bag", "hit": &"hit_bag",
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
		"rule": "Dalszy zasięg, podcina biegaczy.",
		"sound": &"whoosh_cane", "hit": &"hit_cane",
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
	BEATER: {
		"name": "Trzepaczka",
		"rule": "Cztery szybkie, szerokie ciosy. Trafienie oddaje siły. Bije słabo, ale często.",
		"price": 45,
		"sound": &"whoosh_cane", "hit": &"hit_cane",
		"radius": 0.3,
		"light": [
			{"windup": 0.1, "active": 0.11, "recover": 0.16, "damage": 6.5, "push": 1.2, "lunge": 0.3, "refund": 5.0,
				"from": Vector2(-1.5, 0.35), "to": Vector2(0.8, -0.2), "twist": 0.55, "bend": 0.08},
			{"windup": 0.09, "active": 0.11, "recover": 0.16, "damage": 6.5, "push": 1.2, "lunge": 0.3, "refund": 5.0,
				"from": Vector2(1.35, 0.35), "to": Vector2(-0.8, -0.2), "twist": -0.5, "bend": 0.08},
			{"windup": 0.09, "active": 0.11, "recover": 0.16, "damage": 6.5, "push": 1.2, "lunge": 0.3, "refund": 5.0,
				"from": Vector2(-1.4, -0.35), "to": Vector2(0.8, 0.4), "twist": 0.5, "bend": 0.05},
			{"windup": 0.14, "active": 0.12, "recover": 0.3, "damage": 12.0, "push": 4.4, "lunge": 0.35, "refund": 5.0,
				"from": Vector2(-0.35, 2.2), "to": Vector2(0.15, -0.5), "twist": 0.3, "bend": 0.4},
		],
		"heavy": {"windup": 0.3, "active": 0.24, "recover": 0.36, "damage": 20.0, "push": 6.0, "lunge": 0.4,
			"stamina": 20.0, "heavy": true, "spin": true,
			"from": Vector2(-1.7, 0.1), "to": Vector2(0.9, 0.1), "twist": 0.7, "bend": 0.1},
	},
	PIN: {
		"name": "Wałek do ciasta",
		"rule": "Kto oberwie, długo stoi oszołomiony. Trzeci cios przebija tarczę. Trzeba podejść blisko.",
		"price": 35,
		"sound": &"whoosh_bag", "hit": &"hit_cane",
		"radius": 0.18,
		"light": [
			{"windup": 0.13, "active": 0.12, "recover": 0.22, "damage": 10.0, "push": 1.0, "lunge": 0.4, "stun": 0.95,
				"from": Vector2(-1.3, 0.6), "to": Vector2(0.6, -0.15), "twist": 0.5, "bend": 0.1},
			{"windup": 0.13, "active": 0.12, "recover": 0.23, "damage": 10.0, "push": 1.0, "lunge": 0.4, "stun": 0.95,
				"from": Vector2(1.2, 0.5), "to": Vector2(-0.7, -0.15), "twist": -0.5, "bend": 0.1},
			{"windup": 0.2, "active": 0.12, "recover": 0.36, "damage": 17.0, "push": 3.4, "lunge": 0.45, "stun": 1.2, "breaks": true,
				"from": Vector2(-0.3, 2.3), "to": Vector2(0.1, -0.3), "twist": 0.3, "bend": 0.42},
		],
		"heavy": {"windup": 0.38, "active": 0.14, "recover": 0.46, "damage": 30.0, "push": 4.0, "lunge": 0.5,
			"stamina": 24.0, "heavy": true, "stun": 1.6,
			"from": Vector2(0.0, 2.5), "to": Vector2(0.0, -0.4), "twist": 0.2, "bend": 0.5, "both": true},
	},
	UMBRELLA: {
		"name": "Parasolka",
		"rule": "Blok prawie nie męczy, a otwarta zatrzyma wodę i bas. Sztych jest wolny.",
		"price": 60,
		"guard": 0.3, "shelter": true,
		"sound": &"whoosh_cane", "hit": &"hit_cane",
		"radius": 0.13,
		"light": [
			{"windup": 0.2, "active": 0.13, "recover": 0.28, "damage": 9.0, "push": 2.4, "lunge": 0.35, "thrust": true,
				"from": Vector2(-0.4, -0.1), "to": Vector2(0.1, 0.0), "twist": 0.5, "bend": 0.1},
			{"windup": 0.18, "active": 0.13, "recover": 0.28, "damage": 9.0, "push": 2.4, "lunge": 0.35, "thrust": true,
				"from": Vector2(-0.3, 0.2), "to": Vector2(0.15, 0.12), "twist": 0.45, "bend": 0.08},
			{"windup": 0.22, "active": 0.14, "recover": 0.42, "damage": 15.0, "push": 5.0, "lunge": 0.4,
				"from": Vector2(-1.5, 0.2), "to": Vector2(0.8, 0.0), "twist": 0.55, "bend": 0.08},
		],
		"heavy": {"windup": 0.36, "active": 0.2, "recover": 0.5, "damage": 18.0, "push": 11.0, "lunge": 0.8,
			"stamina": 24.0, "heavy": true, "thrust": true, "opens": true,
			"from": Vector2(-0.3, 0.0), "to": Vector2(0.05, 0.05), "twist": 0.4, "bend": 0.12},
	},
	POTATOES: {
		"name": "Siatka z ziemniakami",
		"rule": "Przewraca lekkich każdym ciosem. Dwa kilo waży tyle co cztery: męczy też lekki cios.",
		"sound": &"whoosh_bag", "hit": &"hit_bag",
		"radius": 0.24,
		"light": [
			{"windup": 0.28, "active": 0.16, "recover": 0.32, "damage": 16.0, "push": 4.2, "lunge": 0.35, "cost": 9.0, "fells": true,
				"from": Vector2(-1.6, -0.2), "to": Vector2(0.9, 0.05), "twist": 0.65, "bend": 0.1},
			{"windup": 0.26, "active": 0.16, "recover": 0.34, "damage": 17.0, "push": 4.2, "lunge": 0.35, "cost": 9.0, "fells": true,
				"from": Vector2(1.45, -0.1), "to": Vector2(-0.9, 0.05), "twist": -0.6, "bend": 0.1},
			{"windup": 0.34, "active": 0.14, "recover": 0.5, "damage": 26.0, "push": 6.5, "lunge": 0.4, "cost": 9.0, "fells": true, "breaks": true,
				"from": Vector2(-0.3, 2.2), "to": Vector2(0.15, -0.4), "twist": 0.3, "bend": 0.46},
		],
		"heavy": {"windup": 0.5, "active": 0.2, "recover": 0.62, "damage": 42.0, "push": 8.5, "lunge": 0.5,
			"stamina": 34.0, "heavy": true, "spin": true,
			"from": Vector2(-1.7, -0.4), "to": Vector2(0.9, 0.2), "twist": 0.7, "bend": 0.14},
	},
}

## "Pośpiech na autobus": out of a sprint she goes through whoever is in the way.
const RUSH := {"windup": 0.06, "active": 0.36, "recover": 0.34, "damage": 14.0, "push": 7.0, "lunge": 4.0,
	"stamina": 25.0, "heavy": true, "ram": 0.85,
	"from": Vector2(0.9, -0.7), "to": Vector2(0.9, -0.7), "twist": 0.8, "bend": 0.45, "folded": 1.9}
