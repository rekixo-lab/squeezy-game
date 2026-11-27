class_name Characters
extends RefCounted

# Shop ke characters. Naya character jodna ho to:
#  1. tools/char se uska .glb banao (dekho tools/char/README.md)
#  2. tools/char_portrait.gd se uski photo (ui/v2/char_<id>.png)
#  3. yahan LIST mein ek line
#
# model   : .glb (Squeezy Man jaisa rig + 9 animations)
# scale   : game mein kitna bada
# hip_y   : glb mein kamar (hips) ki unchai (pair y=0); khade hone par player origin = kamar
# pivot   : flip ka centre (pet ki unchai, glb units)
# sit_h   : baithne par kamar cheez ke upar kitni (game units)
# coins   : daam coins mein (0 = nahi)
# diamonds: daam diamonds mein (0 = nahi). Dono 0 = free
# type    : "human" ya "animal" (Character screen ke tab)

const DEFAULT := "squeezy"

## TEST: sab characters free (Rahul sab ko test karna chahta hai, Nov 2026).
## DHYAN: release se pehle false karo, warna daam (coins/diamonds) nahi lagenge.
const TEST_ALL_FREE := false

# Strongman hata diya (Rahul, Nov 2026: acha nahi lag raha tha). Uski purani line:
#   id strongman, human, hero_strongman.glb, scale 1.0, hip_y 0.86, pivot 0.95, 40000 coins
const LIST := [
	{"id": "squeezy", "type": "human", "name": "Squeezy Man", "model": "res://models/squeezy_man.glb",
		"scale": 1.15, "hip_y": 0.6, "pivot": 0.62, "sit_h": 0.2, "coins": 0, "diamonds": 0, "portrait": "v2/char_squeezy.png"},
	{"id": "panda", "type": "animal", "name": "Panda", "model": "res://models/hero_panda.glb",
		"scale": 1.15, "hip_y": 0.6, "pivot": 0.62, "sit_h": 0.2, "coins": 0, "diamonds": 500, "portrait": "v2/char_panda.png"},
	{"id": "orangutan", "type": "animal", "name": "Orangutan", "model": "res://models/hero_orangutan.glb",
		"scale": 1.15, "hip_y": 0.6, "pivot": 0.62, "sit_h": 0.2, "coins": 0, "diamonds": 300, "portrait": "v2/char_orangutan.png"},
	{"id": "polarbear", "type": "animal", "name": "Polar Bear", "model": "res://models/hero_polarbear.glb",
		"scale": 1.15, "hip_y": 0.6, "pivot": 0.62, "sit_h": 0.2, "coins": 0, "diamonds": 1000, "portrait": "v2/char_polarbear.png"},
]


static func info(id: String) -> Dictionary:
	for c in LIST:
		if c.id == id:
			return c
	return LIST[0]


static func current() -> Dictionary:
	return info(GameData.character)


static func owned(id: String) -> bool:
	if TEST_ALL_FREE:
		return true
	var c := info(id)
	return (c.coins == 0 and c.diamonds == 0) or GameData.owned_chars.has(id)
