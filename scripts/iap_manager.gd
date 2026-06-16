extends Node

# -----------------------------------------------------------------------
# IN-APP PURCHASES
# Plugin: https://github.com/godot-package-manager/godot-iap
# Or use RevenueCat SDK via Android plugin bridge.
#
# Define these product IDs in Google Play Console under
# Monetize > Products > In-app products, then mirror them here.
# -----------------------------------------------------------------------

const PRODUCTS = {
	"coins_small":   { "coins": 500,  "gems": 0,  "price_display": "$0.99" },
	"coins_medium":  { "coins": 2000, "gems": 0,  "price_display": "$2.99" },
	"coins_large":   { "coins": 6000, "gems": 0,  "price_display": "$6.99" },
	"gems_small":    { "coins": 0,    "gems": 10, "price_display": "$1.99" },
	"gems_medium":   { "coins": 0,    "gems": 30, "price_display": "$4.99" },
	"gems_large":    { "coins": 0,    "gems": 80, "price_display": "$9.99" },
	"no_ads":        { "coins": 0,    "gems": 0,  "price_display": "$2.99", "removes_ads": true },
}

signal purchase_success(product_id: String)
signal purchase_failed(product_id: String)

func _ready():
	if OS.get_name() != "Android":
		return
	if not Engine.has_singleton("GodotGooglePlayBilling"):
		push_warning("IAP plugin not found.")
		return
	var iap = Engine.get_singleton("GodotGooglePlayBilling")
	iap.startConnection()
	iap.connect("purchase_completed", _on_purchase_completed)
	iap.connect("purchase_error", _on_purchase_error)

func purchase(product_id: String):
	if not PRODUCTS.has(product_id):
		return
	if OS.get_name() != "Android":
		# Simulate in editor
		_grant(product_id)
		return
	if Engine.has_singleton("GodotGooglePlayBilling"):
		Engine.get_singleton("GodotGooglePlayBilling").purchase(product_id)

func _on_purchase_completed(purchase_token: String, product_id: String):
	_grant(product_id)
	emit_signal("purchase_success", product_id)

func _on_purchase_error(_error_code: int, product_id: String):
	emit_signal("purchase_failed", product_id)

func _grant(product_id: String):
	var p = PRODUCTS.get(product_id, {})
	if p.get("coins", 0) > 0:
		SaveData.add_coins(p["coins"])
	if p.get("gems", 0) > 0:
		SaveData.add_gems(p["gems"])
	if p.get("removes_ads", false):
		SaveData.data["no_ads"] = true
		SaveData.save()
	SoundManager.play("reward")
