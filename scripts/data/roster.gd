class_name BxRoster
extends RefCounted
## Original fictional fighters. No real boxer's name, likeness or identity is used.
## 7 archetypes x 8 fighters = 56 entries; every one has a distinct identity.

const ARCHETYPES := ["technical", "pressure", "counterpuncher", "defensive", "power", "balanced", "combos"]
const DIVISIONS := ["Flyweight", "Bantamweight", "Featherweight", "Lightweight", "Welterweight", "Middleweight", "Light Heavyweight", "Heavyweight"]

const FIRST := ["Rohan", "Kabir", "Mateo", "Elias", "Tariq", "Nico", "Jiro", "Kofi", "Dante", "Yusuf", "Soren", "Mika", "Andre", "Emil", "Rafe", "Caleb", "Sami", "Luca", "Bruno", "Aarav", "Owen", "Piotr", "Kai", "Jalen", "Marco", "Dev", "Ivan", "Theo", "Hugo", "Nate"]
const LAST := ["Kade", "Moreau", "Vargas", "Okafor", "Sato", "Reyes", "Bhatt", "Lund", "Castillo", "Hale", "Ibarra", "Kelemen", "Novak", "Petrov", "Solis", "Vance", "Wynn", "Zaman", "Duran", "Frost", "Gill", "Holt", "Iqbal", "Jansen", "Kessler", "Lowe", "Mercer", "Nolan", "Ortega", "Quinn"]
const NICK := ["The Metronome", "Iron Ledger", "Glass Cannon", "The Anchor", "Red Tally", "The Archivist", "Night Shift", "Blackwater", "The Clockmaker", "Second Wind", "The Verdict", "Cold Open", "The Long Count", "Southpaw Saint", "The Broker", "Sawdust", "The Undertaker's Son", "Copperline", "The Quiet Hour", "Sudden", "The Almanac", "Hard Six", "The Cartographer", "Thunderhead", "The Finisher", "Low Tide", "The Reckoner", "Half-Step", "Gold Teeth", "The Last Bell"]
const COUNTRIES := ["India", "France", "Mexico", "Nigeria", "Japan", "Philippines", "Brazil", "USA", "UK", "Poland", "Spain", "Canada", "Ghana", "Colombia", "Ireland", "Argentina", "Puerto Rico", "Cuba", "Kazakhstan", "Australia"]
const HOMETOWNS := ["Mumbai", "Lyon", "Tijuana", "Lagos", "Osaka", "Cebu", "Salvador", "Detroit", "Sheffield", "Krakow", "Seville", "Montreal", "Accra", "Cali", "Dublin", "Rosario", "Bayamon", "Havana", "Almaty", "Perth"]
const SKIN := [Color(0.73, 0.53, 0.39), Color(0.55, 0.38, 0.26), Color(0.36, 0.26, 0.19), Color(0.86, 0.68, 0.55), Color(0.47, 0.34, 0.26), Color(0.64, 0.46, 0.34)]
const TRUNKS := [Color(0.82, 0.12, 0.12), Color(0.12, 0.25, 0.75), Color(0.1, 0.55, 0.3), Color(0.55, 0.15, 0.65), Color(0.92, 0.72, 0.1), Color(0.1, 0.1, 0.12), Color(0.9, 0.45, 0.1), Color(0.1, 0.55, 0.65)]
const GLOVES := [Color(0.85, 0.1, 0.1), Color(0.12, 0.12, 0.16), Color(0.9, 0.85, 0.2), Color(0.2, 0.35, 0.8), Color(0.92, 0.92, 0.95), Color(0.1, 0.6, 0.3)]
const HAIR := [Color(0.07, 0.05, 0.04), Color(0.2, 0.12, 0.07), Color(0.45, 0.3, 0.16), Color(0.75, 0.65, 0.45), Color(0.55, 0.55, 0.58), Color(0.15, 0.1, 0.08)]


static func all() -> Array:
	## deterministic generation: same index -> same fighter everywhere
	var out: Array = []
	for i in range(56):
		out.append(make(i))
	return out


static func make(i: int) -> Dictionary:
	var arch: String = ARCHETYPES[i % ARCHETYPES.size()]
	var div: String = DIVISIONS[i % DIVISIONS.size()]
	# second cycle (i >= 30) shifts the first name so no two fighters share a full name
	var cyc: int = i / FIRST.size()
	var fname: String = FIRST[(i + cyc * 11) % FIRST.size()]
	var lname: String = LAST[(i * 7 + 3 + cyc * 5) % LAST.size()]
	var nick: String = NICK[(i * 5 + 1) % NICK.size()]
	var country: String = COUNTRIES[i % COUNTRIES.size()]
	var base_overall: int = 58 + (i * 13) % 32   # 58..89
	var power := 1.0
	var speed := 1.0
	var chin := 1.0
	match arch:
		"technical": power = 0.93; speed = 1.08; chin = 1.0
		"pressure": power = 1.0; speed = 1.04; chin = 1.08
		"counterpuncher": power = 1.06; speed = 1.02; chin = 1.04
		"defensive": power = 0.94; speed = 1.0; chin = 1.12
		"power": power = 1.26; speed = 0.94; chin = 0.94
		"balanced": power = 1.0; speed = 1.0; chin = 1.0
		"combos": power = 0.98; speed = 1.12; chin = 0.96
	var h: float = 1.66 + float((i * 3) % 6) * 0.04   # 1.66..1.86
	return {
		"id": "f%02d" % i,
		"index": i,
		"name": fname + " " + lname,
		"nickname": nick,
		"country": country,
		"hometown": HOMETOWNS[i % HOMETOWNS.size()],
		"division": div,
		"archetype": arch,
		"stance": "Southpaw" if i % 5 == 0 else "Orthodox",
		"height": h,
		"reach": 1.62 + (h - 1.66) * 1.05,
		"overall": base_overall,
		"power": power,
		"speed": speed,
		"chin": chin,
		"skin": SKIN[i % SKIN.size()],
		"trunks": TRUNKS[i % TRUNKS.size()],
		"gloves": GLOVES[(i * 3) % GLOVES.size()],
		"hair": HAIR[(i * 2 + 1) % HAIR.size()],
		"headband": (i % 4) == 0,
		"record": "%d-%d-%d" % [max(0, (base_overall - 50) / 2 + i % 5), max(0, (i * 3) % 9), i % 3],
		"bio": "A %s %s who fights out of %s." % [arch, div.to_lower(), HOMETOWNS[i % HOMETOWNS.size()]],
		"preferred": _preferred(arch),
	}


static func _preferred(arch: String) -> Array:
	match arch:
		"technical": return ["jab", "straight", "jab", "body_l"]
		"pressure": return ["hook_l", "hook_r", "body_l", "hook_l"]
		"counterpuncher": return ["straight", "uppercut_r", "hook_r"]
		"defensive": return ["jab", "straight"]
		"power": return ["hook_r", "uppercut_r", "straight"]
		"balanced": return ["jab", "straight", "hook_l"]
		"combos": return ["jab", "hook_l", "hook_r", "body_r"]
		_: return ["jab", "straight"]
