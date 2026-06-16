extends Node

# -----------------------------------------------------------------------
# ADMOB INTEGRATION
# Plugin: https://github.com/Poing-Studios/godot-admob-plugin
# Install: download release zip, extract to addons/, enable in Project Settings
#
# Replace ALL_CAPS values with your real AdMob IDs from admob.google.com
# Test IDs are hardcoded below for development — swap before release.
# -----------------------------------------------------------------------

const ADMOB_APP_ID       = "ca-app-pub-3940256099942544~3347511713"  # TEST
const REWARDED_AD_ID     = "ca-app-pub-3940256099942544/5224354917"  # TEST
const INTERSTITIAL_AD_ID = "ca-app-pub-3940256099942544/1033173712"  # TEST

var rewarded_ad_loaded: bool = false
var pending_reward_callback: Callable

signal ad_reward_granted(coins: int)
signal ad_failed

func _ready():
	# Only initialize AdMob on Android
	if OS.get_name() != "Android":
		return
	if not Engine.has_singleton("AdMob"):
		push_warning("AdMob plugin not found. Add it via addons/.")
		return

	var admob = Engine.get_singleton("AdMob")
	admob.initialize(ADMOB_APP_ID, true)  # true = test mode during dev; set false for release
	admob.connect("rewarded_ad_loaded", _on_rewarded_loaded)
	admob.connect("rewarded_ad_failed_to_load", _on_rewarded_failed)
	admob.connect("rewarded_ad_rewarded", _on_rewarded)
	_load_rewarded()

func _load_rewarded():
	if OS.get_name() != "Android" or not Engine.has_singleton("AdMob"):
		return
	Engine.get_singleton("AdMob").load_rewarded_ad(REWARDED_AD_ID)

func show_rewarded(on_reward: Callable):
	if OS.get_name() != "Android":
		# In editor/PC: simulate reward immediately for testing
		on_reward.call()
		return
	if not rewarded_ad_loaded:
		emit_signal("ad_failed")
		return
	pending_reward_callback = on_reward
	Engine.get_singleton("AdMob").show_rewarded_ad()

func _on_rewarded_loaded():
	rewarded_ad_loaded = true

func _on_rewarded_failed(_error_code):
	rewarded_ad_loaded = false
	emit_signal("ad_failed")

func _on_rewarded(_currency, _amount):
	rewarded_ad_loaded = false
	if pending_reward_callback.is_valid():
		pending_reward_callback.call()
	_load_rewarded()  # preload next ad immediately
