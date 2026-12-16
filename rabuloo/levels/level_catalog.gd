class_name LevelCatalog
extends RefCounted
## Zoznam úrovní. "free": true = zadarmo, ostatné sa odomknú jedným nákupom.
## Mechanika: dieťa ťahá "items" na "targets" so zhodným "match".
## Farby sú hex reťazce; "voice" = názov súboru v res://audio/voice/ (bez .ogg).

const LEVELS := [
	{
		"id": "farby",
		"title": "Farby",
		"free": true,
		"intro": "Daj každú guľôčku do jamky s rovnakou farbou.",
		"voice": "intro_farby",
		"items": [
			{"kind": "circle", "color": "#e8574a", "match": "red"},
			{"kind": "circle", "color": "#4a8be8", "match": "blue"},
			{"kind": "circle", "color": "#f5c542", "match": "yellow"},
		],
		"targets": [
			{"kind": "circle", "color": "#e8574a", "match": "red"},
			{"kind": "circle", "color": "#4a8be8", "match": "blue"},
			{"kind": "circle", "color": "#f5c542", "match": "yellow"},
		],
	},
	{
		"id": "tvary",
		"title": "Tvary",
		"free": true,
		"intro": "Nájdi pre každý tvar jeho domček.",
		"voice": "intro_tvary",
		"items": [
			{"kind": "circle", "color": "#6cc070", "match": "circle"},
			{"kind": "square", "color": "#6cc070", "match": "square"},
			{"kind": "triangle", "color": "#6cc070", "match": "triangle"},
		],
		"targets": [
			{"kind": "circle", "color": "#9a8f80", "match": "circle"},
			{"kind": "square", "color": "#9a8f80", "match": "square"},
			{"kind": "triangle", "color": "#9a8f80", "match": "triangle"},
		],
	},
	{
		"id": "farby_tvary",
		"title": "Farby a tvary",
		"free": true,
		"intro": "Teraz pozor na farbu aj tvar!",
		"voice": "intro_farby_tvary",
		"items": [
			{"kind": "star", "color": "#f5c542", "match": "star"},
			{"kind": "heart", "color": "#e8574a", "match": "heart"},
			{"kind": "square", "color": "#4a8be8", "match": "square"},
		],
		"targets": [
			{"kind": "star", "color": "#f5c542", "match": "star"},
			{"kind": "heart", "color": "#e8574a", "match": "heart"},
			{"kind": "square", "color": "#4a8be8", "match": "square"},
		],
	},
	{
		"id": "styri_tvary",
		"title": "Štyri tvary",
		"free": false,
		"intro": "Štyri tvary, štyri domčeky. Zvládneš to!",
		"voice": "intro_styri_tvary",
		"items": [
			{"kind": "circle", "color": "#b07ae0", "match": "circle"},
			{"kind": "square", "color": "#b07ae0", "match": "square"},
			{"kind": "triangle", "color": "#b07ae0", "match": "triangle"},
			{"kind": "star", "color": "#b07ae0", "match": "star"},
		],
		"targets": [
			{"kind": "circle", "color": "#9a8f80", "match": "circle"},
			{"kind": "square", "color": "#9a8f80", "match": "square"},
			{"kind": "triangle", "color": "#9a8f80", "match": "triangle"},
			{"kind": "star", "color": "#9a8f80", "match": "star"},
		],
	},
	{
		"id": "hviezdicky",
		"title": "Hviezdičky",
		"free": false,
		"intro": "Hviezdičky sa stratili. Pomôžeme im domov?",
		"voice": "intro_hviezdicky",
		"items": [
			{"kind": "star", "color": "#e8574a", "match": "red"},
			{"kind": "star", "color": "#4a8be8", "match": "blue"},
			{"kind": "star", "color": "#6cc070", "match": "green"},
			{"kind": "star", "color": "#f5c542", "match": "yellow"},
		],
		"targets": [
			{"kind": "star", "color": "#e8574a", "match": "red"},
			{"kind": "star", "color": "#4a8be8", "match": "blue"},
			{"kind": "star", "color": "#6cc070", "match": "green"},
			{"kind": "star", "color": "#f5c542", "match": "yellow"},
		],
	},
	{
		"id": "srdiecka",
		"title": "Srdiečka",
		"free": false,
		"intro": "Každé srdiečko má svoju farbu.",
		"voice": "intro_srdiecka",
		"items": [
			{"kind": "heart", "color": "#e8574a", "match": "red"},
			{"kind": "heart", "color": "#f08bb4", "match": "pink"},
			{"kind": "heart", "color": "#b07ae0", "match": "purple"},
			{"kind": "heart", "color": "#f59a42", "match": "orange"},
		],
		"targets": [
			{"kind": "heart", "color": "#e8574a", "match": "red"},
			{"kind": "heart", "color": "#f08bb4", "match": "pink"},
			{"kind": "heart", "color": "#b07ae0", "match": "purple"},
			{"kind": "heart", "color": "#f59a42", "match": "orange"},
		],
	},
]


static func count() -> int:
	return LEVELS.size()


static func get_level(index: int) -> Dictionary:
	return LEVELS[clampi(index, 0, LEVELS.size() - 1)]


static func paid_count() -> int:
	var n := 0
	for lvl in LEVELS:
		if not lvl["free"]:
			n += 1
	return n
