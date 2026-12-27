extends RefCounted
## Enemy data. "windup" is the time a player has to read and answer an attack. Keep it
## above Tell.LEAD, or the flash comes too late.

const JAB := {"windup": 0.5, "active": 0.12, "recover": 0.22, "damage": 8.0, "push": 2.2, "reach": 1.35, "lunge": 0.5,
	"from": Vector2(-0.5, -0.2), "to": Vector2(0.12, 0.02), "twist": 0.5, "bend": 0.1, "thrust": true}
const HOOK := {"windup": 0.42, "active": 0.13, "recover": 0.55, "damage": 10.0, "push": 3.0, "reach": 1.35, "lunge": 0.5,
	"from": Vector2(-1.5, 0.05), "to": Vector2(0.7, 0.05), "twist": 0.6, "bend": 0.12}
const HAMMER := {"windup": 0.85, "active": 0.14, "recover": 0.95, "damage": 22.0, "push": 5.0, "reach": 1.5, "lunge": 0.55,
	"heavy": true, "from": Vector2(-0.35, 2.1), "to": Vector2(0.1, -0.4), "twist": 0.35, "bend": 0.4}
const DASH := {"windup": 0.42, "active": 0.16, "recover": 0.42, "damage": 8.0, "push": 2.6, "reach": 1.4, "lunge": 1.0,
	"from": Vector2(-1.3, 0.2), "to": Vector2(0.6, -0.1), "twist": 0.6, "bend": 0.2}

const DATA := {
	&"napastnik": {"name": "Napastnik", "health": 46.0, "speed": 3.1, "ring": 2.7, "size": 1.05,
		"cooldown": 1.1, "combo": [JAB, HOOK], "retreat": 0.75},
	&"ochroniarz": {"name": "Ochroniarz", "health": 80.0, "speed": 2.2, "ring": 2.2, "size": 1.18,
		"cooldown": 1.5, "combo": [HAMMER], "retreat": 0.0, "shield": true, "sturdy": true},
	&"biegacz": {"name": "Biegacz", "health": 34.0, "speed": 4.9, "ring": 3.5, "size": 0.97,
		"cooldown": 1.5, "combo": [DASH], "retreat": 0.9, "flanker": true},
	&"janusz": {"name": "Janusz Beton", "title": "król strzeżonego parkingu", "health": 230.0, "speed": 2.7, "ring": 2.4, "size": 1.36,
		"cooldown": 0.9, "combo": [], "retreat": 0.0, "sturdy": true, "anchored": true},
	# Queue-jumpers of 1981. They want the door, see cutter.gd.
	&"cwaniak": {"name": "Cwaniak", "health": 26.0, "speed": 2.3, "ring": 2.4, "size": 1.04,
		"cooldown": 1.2, "combo": [JAB], "retreat": 0.6, "quarrelsome": true},
	&"spryciarz": {"name": "Spryciarz", "health": 16.0, "speed": 3.5, "ring": 3.0, "size": 0.96,
		"cooldown": 1.4, "combo": [DASH], "retreat": 0.8},
	&"kierownik": {"name": "Pan kierownik", "health": 58.0, "speed": 1.7, "ring": 2.2, "size": 1.14,
		"cooldown": 1.3, "combo": [HAMMER], "retreat": 0.0, "sturdy": true, "quarrelsome": true},
	# Blows of the king of the allotments are in king.gd.
	&"krol": {"name": "Zygmunt III Wąż", "title": "król działkowców", "tint": Color("ffc93a"), "health": 320.0, "speed": 2.5, "ring": 2.6, "size": 1.24,
		"cooldown": 1.0, "combo": [], "retreat": 0.0, "sturdy": true, "anchored": true, "prop": &"rake"},
	# DJ Sebix strikes on the beat, see sebix.gd.
	&"sebix": {"name": "DJ Sebix", "title": "trzecia noc bez przerwy", "tint": Color("45e0ff"), "health": 350.0, "speed": 3.3, "ring": 2.8, "size": 1.1,
		"cooldown": 1.0, "combo": [], "retreat": 0.5, "sturdy": true, "anchored": true, "prop": &"mic"},
	# The Promocja sisters. Their blows are in sister.gd.
	&"danka": {"name": "Danka Rabat", "health": 200.0, "speed": 2.5, "ring": 2.4, "size": 1.14,
		"cooldown": 1.3, "combo": [], "retreat": 0.0, "sturdy": true, "anchored": true, "prop": &"tote"},
	&"baska": {"name": "Baśka Gratis", "health": 140.0, "speed": 4.6, "ring": 3.3, "size": 0.98,
		"cooldown": 1.3, "combo": [], "retreat": 0.7, "prop": &"handbell"},
}
