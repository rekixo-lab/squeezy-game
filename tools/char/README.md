# Squeezy Man: character pack

## Kya hai isme
| File | Kaam |
|---|---|
| `models/squeezy_man.glb` | Rigged, animated character (~27k tris, 6 materials, 19 bones) |
| `scripts/squeezy_man.gd` | `SqueezyMan` node: animation, mota hona, face expressions, squash-jiggle |
| `scripts/squeezy_preview.gd` + `scenes/squeezy_preview.tscn` | Test scene: buttons se har animation, slider se fat |
| `tools/char/` | Character banane wala Python source (shape badalna ho to) |

## Project me lagana
1. `models/`, `scripts/`, `scenes/` folders ko apne Godot project me copy karo (same naam ke folders me).
2. Godot khud .glb import kar lega. Phir `scenes/squeezy_preview.tscn` kholo aur **F6** dabao. Saari animations aur fat slider check kar lo.
3. `player.gd` me player ka model hata ke ye lagao:
```gdscript
var man := SqueezyMan.new()
func _ready():
    add_child(man)
```

## player.gd se kaise chalana hai
| Game event | Call |
|---|---|
| Tap / jump shuru | `man.jump()` → crouch + launch, phir apne-aap ball (tuck) ban jata hai |
| Hawa me flip | `man.set_flip_angle(angle)`. Ye pet ke level par ghoomta hai, pair ke level par nahi |
| Fruit ke upar girne se pehle | `man.start_falling()` → pair aage, haath upar, munh khula |
| Fruit pe land | `man.smash(0.08)` → butt-slam squash, pet jiggle, baith jata hai, aur 0.08 mota ho jata hai |
| Finish line | `man.win()` (victory dance) |
| Paani me gira | `man.fall_off()` (haath-pair maarta hai) / `man.lose()` (udaas) |
| Level start | `man.set_fat(0.0, true)` |

`smash_finished` signal tab aata hai jab smash animation khatam ho jati hai.

## Animations (glb ke andar)
`idle`, `jump`, `tuck`, `fall`, `smash`, `sit`, `victory`, `fail`, `sad`. Loop wali animations script me khud set ho jati hain.

## Blend shapes
`fat` (0 = chubby, 1 = bahut mota), `blink`, `mouth_open`, `brows_up`. Inhe script khud chalati hai: aankh apne-aap jhapakti hai, girte waqt munh khulta hai.

## Notes
- Front direction +Z hai, pair y=0 par hain, height ~1.65 units. Fruits 1 unit ke hain, isliye character fruit se thoda bada dikhega (video jaisa). Agar chhota/bada chahiye to `man.scale` badlo.
- Colours, AO aur gaalon ki laali vertex colours me baked hai, isliye koi texture file nahi hai. Mobile pe halka chalega.

## Naya character (Nov 2026): Strongman
Shape: `character_strongman.py` (same skeleton `J` -> same rig + 9 animations). Pipeline `CHAR` env se character chunti hai
(`charsel.py`), default = Squeezy Man (`character.py`).

Ek baar setup (Ubuntu; Python 3.14 me venv ke liye package chahiye):
```
sudo apt install python3.14-venv
python3 -m venv tools/char/.venv
tools/char/.venv/bin/pip install numpy scipy scikit-image pillow
```
Banana (project root se):
```
tools/char/make_character.sh character_strongman models/hero_strongman.glb
```
