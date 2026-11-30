class_name Ads
extends Node
## AdMob interstitial (level complete ke baad) + rewarded (Shop: ad dekho, coins pao) + Google UMP consent.
## Niyam (scripts/ads_config.gd): level 1-2 par ad nahi, do ads ke beech 45s, ad taiyaar na ho
## ya internet na ho to game bina ruke aage. Desktop / editor par sab kuch no-op.
## Debug build = Google TEST ad IDs, release build = asli IDs.

static var I: Ads

signal consent_changed           # consent / privacy status badla (Settings button ke liye)

var enabled := false             # Android + plugin mila
var can_request := false         # consent ke baad ads maang sakte hain
var initialized := false
var _ad: InterstitialAd = null
var _loading := false
var _retry_sec := 15.0
var _last_shown := -1000.0       # seconds (Time.get_ticks_msec)
var _on_done: Callable = Callable()
var _showing := false
var _was_muted := false
var _show_id := 0               # har ad ka apna number (purane timers/callbacks se bachav)
var _visible_id := -1            # kaunsa ad sach mein screen par aaya
var _rw: RewardedAd = null       # taiyaar rewarded ad
var _rw_loading := false
var _rw_retry := 15.0
var _rw_showing := false

signal rewarded_ready_changed    # Shop button "WATCH AD" / "LOADING" badalne ke liye


func _ready() -> void:
	I = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	enabled = OS.get_name() == "Android" and Engine.has_singleton("PoingGodotAdMob")
	if not enabled:
		return
	_request_consent()


# ------------------------------------------------------------------ consent (UMP)

func _request_consent() -> void:
	var params := ConsentRequestParameters.new()
	if OS.is_debug_build() and AdsConfig.UMP_DEBUG_EEA:
		var dbg := ConsentDebugSettings.new()
		dbg.debug_geography = DebugGeography.Values.EEA
		dbg.test_device_hashed_ids = AdsConfig.TEST_DEVICE_IDS.duplicate()
		params.consent_debug_settings = dbg
	UserMessagingPlatform.consent_information.update(params,
		func() -> void:
			if UserMessagingPlatform.consent_information.get_is_consent_form_available():
				_load_consent_form()
			else:
				_after_consent(),
		func(err: FormError) -> void:
			# Internet nahi / form nahi: pehle se diya consent ho to usi se chalo
			_log("consent update fail: %s" % (err.message if err else "?"))
			_after_consent())


func _load_consent_form() -> void:
	UserMessagingPlatform.load_consent_form(
		func(form: ConsentForm) -> void:
			if UserMessagingPlatform.consent_information.get_consent_status() \
					== ConsentInformation.ConsentStatus.REQUIRED:
				form.show(func(_e: FormError) -> void:
					_after_consent())
			else:
				_after_consent(),
		func(err: FormError) -> void:
			_log("consent form load fail: %s" % (err.message if err else "?"))
			_after_consent())


func _after_consent() -> void:
	var st := UserMessagingPlatform.consent_information.get_consent_status()
	can_request = st == ConsentInformation.ConsentStatus.OBTAINED \
		or st == ConsentInformation.ConsentStatus.NOT_REQUIRED
	_log("consent status=%d can_request=%s" % [st, can_request])
	consent_changed.emit()
	if can_request and not initialized:
		_init_sdk()


## Settings mein "Privacy options" dikhana hai? Sirf UMP ke privacyOptionsRequirementStatus == REQUIRED par
## (GDPR: EEA/UK/CH, aur US state regulations wale users, dono; region UMP khud tay karta hai).
func privacy_options_required() -> bool:
	return enabled and UserMessagingPlatform.consent_information.get_privacy_options_requirement_status() \
		== ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED


func show_privacy_options() -> void:
	if not enabled:
		return
	UserMessagingPlatform.show_privacy_options_form(func(_e: FormError) -> void:
		_after_consent())


# ------------------------------------------------------------------ SDK + interstitial

func _init_sdk() -> void:
	var rc := RequestConfiguration.new()
	rc.max_ad_content_rating = AdsConfig.MAX_CONTENT_RATING
	rc.test_device_ids = AdsConfig.TEST_DEVICE_IDS.duplicate()     # debug + release dono
	MobileAds.set_request_configuration(rc)
	var l := OnInitializationCompleteListener.new()
	l.on_initialization_complete = func(_s: InitializationStatus) -> void:
		initialized = true
		_log("MobileAds initialized (%s)" % ("TEST ids" if OS.is_debug_build() else "release ids"))
		_load()
		_load_rewarded()
	MobileAds.initialize(l)


func _load() -> void:
	if not initialized or not can_request or _loading or _ad != null:
		return
	_loading = true
	var cb := InterstitialAdLoadCallback.new()
	cb.on_ad_loaded = func(ad: InterstitialAd) -> void:
		_loading = false
		_retry_sec = 15.0
		_ad = ad
		_log("interstitial loaded")
	cb.on_ad_failed_to_load = func(err: LoadAdError) -> void:
		_loading = false
		_log("interstitial load fail: %s" % (err.message if err else "?"))
		# Internet nahi ho sakta: thodi der baad phir (har baar zyada intezaar, max 5 min)
		get_tree().create_timer(_retry_sec, true).timeout.connect(_load)
		_retry_sec = minf(_retry_sec * 2.0, 300.0)
	InterstitialAdLoader.new().load(AdsConfig.interstitial_id(), AdRequest.new(), cb)


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


## Level jeetne ke baad (NEXT dabane par) bulao. Ad dikhe ya na dikhe, on_done ZAROOR chalega.
## Shop mein coins se diamonds khareedne ke baad ("THANK YOU!" popup ka OK): wahi interstitial, wahi niyam
## (level_complete jaise): khiladi kam se kam FIRST_AD_LEVEL tak pahuncha ho, pichhle ad se MIN_GAP_SEC,
## ad load na ho to chhod do. Kharidari ke BEECH mein nahi, uske poora hone ke baad (Rahul, 30 Nov 2026).
func after_purchase(on_done: Callable) -> void:
	level_complete(GameData.unlocked, on_done)


func level_complete(level: int, on_done: Callable) -> void:
	var ok := enabled and can_request and _ad != null and not _showing \
		and level >= AdsConfig.FIRST_AD_LEVEL and _now() - _last_shown >= AdsConfig.MIN_GAP_SEC
	if not ok:
		on_done.call()
		_load()
		return
	_on_done = on_done
	_showing = true
	_show_id += 1
	var my_id := _show_id
	var ad := _ad
	_ad = null
	var fs := FullScreenContentCallback.new()
	fs.on_ad_showed_full_screen_content = func() -> void:
		_last_shown = _now()
		_visible_id = my_id
	fs.on_ad_dismissed_full_screen_content = func() -> void:
		ad.destroy()
		_finish(my_id)
	fs.on_ad_failed_to_show_full_screen_content = func(err: AdError) -> void:
		_log("interstitial show fail: %s" % (err.message if err else "?"))
		ad.destroy()
		_finish(my_id)
	ad.full_screen_content_callback = fs
	_mute(true)
	ad.show()
	# Suraksha: agar ad 10s mein screen par aaya hi nahi (koi callback nahi), to game atke nahi.
	# Ad dikh gaya to user ke band karne ka intezaar (purane ad ka timer naye ad ko nahi chhoota).
	get_tree().create_timer(10.0, true).timeout.connect(func() -> void:
		if _showing and _show_id == my_id and _visible_id != my_id:
			_log("ad screen par nahi aaya, aage badh rahe hain")
			_finish(my_id))


func _finish(id: int) -> void:
	if not _showing or id != _show_id:
		return
	_showing = false
	_mute(false)
	var cb := _on_done
	_on_done = Callable()
	if cb.is_valid():
		cb.call()
	_load()


# ------------------------------------------------------------------ rewarded (Shop)

## Rewarded offers dikhane hain? (Android par ID ho; desktop debug mein nakli ad se test)
func rewarded_available() -> bool:
	if enabled:
		return AdsConfig.rewarded_id() != ""
	return OS.is_debug_build()


func rewarded_ready() -> bool:
	if not enabled:
		return OS.is_debug_build()
	return can_request and _rw != null and not _rw_showing


func _load_rewarded() -> void:
	if not initialized or not can_request or _rw_loading or _rw != null or AdsConfig.rewarded_id() == "":
		return
	_rw_loading = true
	var cb := RewardedAdLoadCallback.new()
	cb.on_ad_loaded = func(ad: RewardedAd) -> void:
		_rw_loading = false
		_rw_retry = 15.0
		_rw = ad
		_log("rewarded loaded")
		rewarded_ready_changed.emit()
	cb.on_ad_failed_to_load = func(err: LoadAdError) -> void:
		_rw_loading = false
		_log("rewarded load fail: %s" % (err.message if err else "?"))
		get_tree().create_timer(_rw_retry, true).timeout.connect(_load_rewarded)
		_rw_retry = minf(_rw_retry * 2.0, 300.0)
	RewardedAdLoader.new().load(AdsConfig.rewarded_id(), AdRequest.new(), cb)


## Rewarded ad dikhao. on_closed(earned: bool) ZAROOR chalega (ad band hone / fail hone par).
## earned = true sirf jab user ne poora ad dekha (Google ka reward callback).
func show_rewarded(on_closed: Callable) -> void:
	if not enabled:
		# Desktop debug: nakli ad (turant reward), taaki Shop ka flow test ho sake
		on_closed.call(OS.is_debug_build())
		return
	if not rewarded_ready():
		on_closed.call(false)
		_load_rewarded()
		return
	_rw_showing = true
	var ad := _rw
	_rw = null
	rewarded_ready_changed.emit()
	var earned := [false]
	var done := [false]
	var finish := func() -> void:
		if done[0]:
			return
		done[0] = true
		_rw_showing = false
		_mute(false)
		ad.destroy()
		on_closed.call(earned[0])
		_load_rewarded()
		rewarded_ready_changed.emit()
	var fs := FullScreenContentCallback.new()
	fs.on_ad_showed_full_screen_content = func() -> void:
		_last_shown = _now()          # turant interstitial na aaye
	fs.on_ad_dismissed_full_screen_content = func() -> void:
		# reward callback kabhi dismiss ke thoda baad aata hai: ek frame ruk kar
		get_tree().create_timer(0.3, true).timeout.connect(finish)
	fs.on_ad_failed_to_show_full_screen_content = func(err: AdError) -> void:
		_log("rewarded show fail: %s" % (err.message if err else "?"))
		finish.call()
	ad.full_screen_content_callback = fs
	var rl := OnUserEarnedRewardListener.new()
	rl.on_user_earned_reward = func(_item: RewardedItem) -> void:
		earned[0] = true
	_mute(true)
	ad.show(rl)


# Ad ke dauran game ki saari awaaz (music + sound) band
func _mute(on: bool) -> void:
	var bus := AudioServer.get_bus_index("Master")
	if on:
		_was_muted = AudioServer.is_bus_mute(bus)
		AudioServer.set_bus_mute(bus, true)
	else:
		AudioServer.set_bus_mute(bus, _was_muted)


func _log(msg: String) -> void:
	print("[Ads] ", msg)
