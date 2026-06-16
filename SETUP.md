# Endless Runner — Android Setup Guide

## Prerequisites

```bash
# macOS
brew install godot
brew install --cask android-studio

# Verify
godot --version   # should be 4.x
```

---

## Step 1: Download Free Assets

### Sprites (kenney.nl — all CC0, no attribution required)
```
https://kenney.nl/assets/jumper-pack          → characters + platforms
https://kenney.nl/assets/platformer-art-deluxe → background tiles
```
Place sprites in: `assets/sprites/`

### Sound Effects (freesound.org — filter by CC0)
Search these terms, download as .ogg:
- "cartoon jump" → save as `assets/audio/jump.ogg`
- "coin pickup" → save as `assets/audio/coin.ogg`
- "cartoon fail" → save as `assets/audio/death.ogg`
- "level up fanfare short" → save as `assets/audio/unlock.ogg`
- "reward chime" → save as `assets/audio/reward.ogg`
- "ui click pop" → save as `assets/audio/button.ogg`

### Music (opengameart.org — filter CC0)
Search "happy platformer loop" → save as `assets/audio/music_game.ogg`

---

## Step 2: Open Project in Godot

```bash
godot project.godot
```

Build these scenes manually in the editor (File > New Scene):

| Scene file | Root node type | Purpose |
|---|---|---|
| `scenes/main_menu.tscn` | Control | Title screen |
| `scenes/game.tscn` | Node2D | Main gameplay |
| `scenes/game_over.tscn` | Control | Death + ad prompt |
| `scenes/character_select.tscn` | Control | Shop/unlock screen |
| `scenes/store.tscn` | Control | IAP coin/gem packs |

### game.tscn node tree:
```
Node2D (game.tscn)
├── Camera2D          ← attach camera.gd
├── ParallaxBackground
│   └── ParallaxLayer (background sprite)
├── Ground (StaticBody2D + CollisionShape2D)
├── Player (CharacterBody2D)
│   ├── AnimatedSprite2D
│   ├── CollisionShape2D
│   └── Area2D (hitbox) + CollisionShape2D
├── ObstacleSpawner (Node2D)  ← attach obstacle_spawner.gd
└── HUD (CanvasLayer)
    ├── ScoreLabel
    └── CoinLabel
```

---

## Step 3: Install AdMob Plugin

```bash
cd endless-runner
curl -L https://github.com/Poing-Studios/godot-admob-plugin/releases/latest/download/admob-plugin.zip -o admob.zip
unzip admob.zip -d addons/
rm admob.zip
```

Then in Godot: **Project > Project Settings > Plugins > AdMob → Enable**

---

## Step 4: Android Export Setup

### In Android Studio:
1. Open SDK Manager → install Android SDK Platform 33+
2. Note your SDK path (usually `~/Library/Android/sdk`)

### In Godot:
1. **Editor > Editor Settings > Export > Android**
   - Set Android SDK path to your SDK path above
2. **Project > Export > Add > Android**
3. Fill in:
   - Package: `com.yourname.endlessrunner`
   - Keystore: generate one (instructions below)

### Generate a keystore:
```bash
keytool -genkey -v \
  -keystore endless-runner.keystore \
  -alias endlessrunner \
  -keyalg RSA -keysize 2048 \
  -validity 10000
```
Store this file safely — you need it for every future update.

---

## Step 5: Build APK

```bash
# Debug build (for testing)
godot --headless --export-debug "Android" bin/endless-runner-debug.apk

# Release build (for Play Store)
godot --headless --export-release "Android" bin/endless-runner.aab
```

Play Store requires `.aab` (Android App Bundle), not `.apk`.

---

## Step 6: Google Play Console ($25 one-time)

1. Go to play.google.com/console → pay $25 → verify identity
2. Create app → fill in store listing
3. **Monetize > In-app products** → create these product IDs exactly:
   - `coins_small`, `coins_medium`, `coins_large`
   - `gems_small`, `gems_medium`, `gems_large`
   - `no_ads`
4. Upload your `.aab` to Internal Testing track first
5. Test on a real device before promoting to Production

---

## Step 7: AdMob Setup (free)

1. Go to admob.google.com → create account → add app
2. Get your App ID and Rewarded Ad Unit ID
3. Replace the TEST values in `scripts/ad_manager.gd`:
   ```gdscript
   const ADMOB_APP_ID   = "ca-app-pub-YOUR_REAL_APP_ID"
   const REWARDED_AD_ID = "ca-app-pub-YOUR_REAL_UNIT_ID"
   ```
4. Also add your AdMob App ID to the Android export manifest in Godot:
   - Export > Android > Custom Manifest Additions:
   ```xml
   <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID"
              android:value="ca-app-pub-YOUR_APP_ID"/>
   ```
5. Set `admob.initialize(..., false)` when releasing (disables test mode)

---

## Reskin Checklist (for a new theme)

- [ ] Replace spritesheet in `assets/sprites/chars/`
- [ ] Replace background tiles in `assets/sprites/`
- [ ] Update obstacle sprites
- [ ] Change app name in `project.godot` → `config/name`
- [ ] Swap icon at `assets/sprites/icon.png` (512×512 PNG)
- [ ] New AdMob app ID (create new app in AdMob console)
- [ ] New package name in Android export settings
- [ ] New Play Console listing ($0 — same $25 account)

All scripts, economy, save system, and ads are reused as-is.

---

## File Overview

| File | Purpose |
|---|---|
| `scripts/game_manager.gd` | Score, speed, run lifecycle |
| `scripts/save_data.gd` | Persistent coins/gems/unlocks/high score |
| `scripts/sound_manager.gd` | Centralized SFX + music |
| `scripts/player.gd` | Jump physics, death, coin pickup |
| `scripts/obstacle_spawner.gd` | Procedural obstacle + coin generation |
| `scripts/obstacle.gd` | Scrolling obstacle movement |
| `scripts/coin.gd` | Scrolling coin movement |
| `scripts/camera.gd` | Screen shake on death |
| `scripts/character_registry.gd` | 12 characters, costs, unlock logic |
| `scripts/ad_manager.gd` | AdMob rewarded ads |
| `scripts/iap_manager.gd` | Google Play in-app purchases |
