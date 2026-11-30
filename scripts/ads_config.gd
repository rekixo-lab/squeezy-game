class_name AdsConfig
extends RefCounted
## AdMob IDs + ad niyam EK jagah.
## Debug build (development / phone test) = Google ke TEST IDs. Release build = asli IDs.
## Apne phone par kabhi asli ad par click mat karo (AdMob account ban ho sakta hai).

# --- Asli (sirf release build mein)
const RELEASE_APP_ID := "ca-app-pub-9987799703505828~4755476455"
const RELEASE_INTERSTITIAL := "ca-app-pub-9987799703505828/4508064440"   # level_complete
# Rewarded (Shop "FREE COINS": ad dekho, coins pao). AdMob ad unit "Rewarded ad" (Rahul, 30 Nov 2026).
# Khaali karne par release build mein rewarded offers chhup jaate hain.
const RELEASE_REWARDED := "ca-app-pub-9987799703505828/9092369769"

# --- Google ke official TEST IDs (debug build)
const TEST_APP_ID := "ca-app-pub-3940256099942544~3347511713"
const TEST_INTERSTITIAL := "ca-app-pub-3940256099942544/1033173712"
const TEST_REWARDED := "ca-app-pub-3940256099942544/5224354917"

# --- Niyam
const FIRST_AD_LEVEL := 3            # level 1 aur 2 ke baad koi ad nahi
const MIN_GAP_SEC := 45.0            # do ads ke beech kam se kam itne second
const MAX_CONTENT_RATING := "PG"     # G / PG (code mein bhi, AdMob dashboard mein bhi)

# --- Test devices: in phones par release build mein bhi sirf TEST ads aate hain.
# ID logcat se milta hai (Ads SDK "setTestDeviceIds" / UMP "addTestDeviceHashedId" wali line).
# Dhyan: ye ID signing key par bhi nirbhar hai (Android 8+ ka ANDROID_ID har signing key ka alag).
# Isliye ek hi phone ke DO ID hain: local build (debug/upload key) aur Play Store wala install (Google ki app-signing key).
const TEST_DEVICE_IDS: Array[String] = [
	"7D2A71DA27FCA926F22F631706426DD1",   # Rahul ka Samsung A71 (SM-A715F), local/debug install
	"006F84C3389919A0337892A400319A9E",   # Rahul ka Samsung A71, Play Store (internal testing) install
]

# --- Consent form test: debug build mein UMP ko "EEA user" maan kar form dikhao
# (sirf TEST_DEVICE_IDS wale phones par kaam karta hai).
const UMP_DEBUG_EEA := true


static func interstitial_id() -> String:
	return TEST_INTERSTITIAL if OS.is_debug_build() else RELEASE_INTERSTITIAL


static func rewarded_id() -> String:
	return TEST_REWARDED if OS.is_debug_build() else RELEASE_REWARDED
