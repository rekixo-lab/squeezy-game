class_name Billing
extends RefCounted

# Shop: sirf DIAMONDS packs, game ke COINS se (Rahul, Nov 2026). Coins sirf levels khel kar milte hain.
# Koi asli paisa nahi -> Google Play Billing ki zaroorat nahi.
# (Purane coin packs + Play Billing stub hata diye. Asli-paisa wala shop chahiye ho to dobara banana hoga.)

const PRODUCTS := [
	{"id": "diamonds_100", "kind": "diamonds", "amount": 100, "bags": 1, "coins": 10000},
	{"id": "diamonds_300", "kind": "diamonds", "amount": 300, "bags": 2, "coins": 30000},
	{"id": "diamonds_500", "kind": "diamonds", "amount": 500, "bags": 3, "coins": 50000},
	{"id": "diamonds_1000", "kind": "diamonds", "amount": 1000, "bags": 4, "coins": 100000},
]

# FREE COINS: rewarded ad dekho. "ads" itne ad poore dekhne par "coins" milte hain (Rahul, Nov 2026).
# Har offer ki ginti alag save hoti hai (GameData.ad_offers); poora hone par 0 se dobara.
const AD_OFFERS := [
	{"id": "watch_2", "ads": 2, "coins": 1000},
	{"id": "watch_4", "ads": 4, "coins": 2500},
	{"id": "watch_6", "ads": 6, "coins": 4000},
	{"id": "watch_8", "ads": 8, "coins": 5000},
	{"id": "watch_10", "ads": 10, "coins": 7000},
]


static func ad_progress(o: Dictionary) -> int:
	return int(GameData.ad_offers.get(o.id, 0))


## Ek ad poora dekha: ginti badhao. Offer poora ho gaya to coins do aur 0 se. Return = mile coins (0 = abhi nahi)
static func ad_watched(o: Dictionary) -> int:
	var n := ad_progress(o) + 1
	var got := 0
	if n >= int(o.ads):
		got = int(o.coins)
		GameData.coins += got
		n = 0
	GameData.ad_offers[o.id] = n
	GameData.save_data()
	return got


static func diamond_cost(p: Dictionary) -> int:
	return int(p.coins)


# Coins dekar diamonds (game ke andar ka exchange; Play Billing ki zaroorat nahi). true = mil gaye
static func buy_diamonds_with_coins(p: Dictionary) -> bool:
	var cost := diamond_cost(p)
	if GameData.coins < cost:
		return false
	GameData.coins -= cost
	GameData.diamonds += int(p.amount)
	GameData.save_data()
	return true


static func products(kind: String) -> Array:
	return PRODUCTS.filter(func(p): return p.kind == kind)
