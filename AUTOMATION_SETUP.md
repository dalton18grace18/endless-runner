# Automation Setup Guide
## One-time setup → every future release is `git push`

---

## Step 1: Create GitHub Repository (5 min)

```bash
cd endless-runner
git init
git add .
git commit -m "Initial project"
```

Go to github.com → New repository → name it `endless-runner` → Create

```bash
git remote add origin https://github.com/YOUR_USERNAME/endless-runner.git
git push -u origin main
```

---

## Step 2: Get Your Google Play API Key (15 min)

This lets Fastlane upload to Play Store on your behalf.

1. Go to **play.google.com/console** → your app
2. Left sidebar → **Setup → API access**
3. Click **Link to a Google Cloud project** (create new if prompted)
4. Click **Manage Play Console permissions** → opens Google Cloud Console
5. Left menu → **IAM & Admin → Service Accounts**
6. Click **Create Service Account**
   - Name: `fastlane-deploy`
   - Role: **Service Account User**
7. Click the new service account → **Keys tab** → **Add Key → JSON**
8. A `.json` file downloads — keep it safe, you'll need it next

Back in Play Console:
9. **Setup → API access** → find your new service account → **Grant access**
10. Set permissions: **Release manager** → Save

---

## Step 3: Add GitHub Secrets (10 min)

Go to your GitHub repo → **Settings → Secrets and variables → Actions → New repository secret**

Add these 4 secrets:

### Secret 1: KEYSTORE_BASE64
Your signing keystore, base64 encoded. Run this locally:
```bash
base64 -i endless-runner.keystore | pbcopy
```
Paste the output as the secret value.

### Secret 2: KEYSTORE_ALIAS
The alias you used when generating the keystore (e.g. `endlessrunner`)

### Secret 3: KEYSTORE_PASSWORD
The password you set when generating the keystore.

### Secret 4: PLAY_STORE_JSON_KEY
Open the `.json` file you downloaded in Step 2, copy the entire contents, paste as the secret value.

---

## Step 4: Update export_presets.cfg

In your Godot project, after configuring the Android export, your `export_presets.cfg`
will have keystore fields. Replace the actual values with these placeholders so the
GitHub Actions workflow can substitute them:

```ini
keystore/release="KEYSTORE_PATH"
keystore/release_user="KEYSTORE_USER"
keystore/release_password="KEYSTORE_PASS"
```

Commit this file — the real values never touch your repo, only GitHub Secrets.

---

## Step 5: Install Fastlane Locally (5 min)

```bash
cd endless-runner
gem install bundler
bundle install
```

Test your credentials without uploading:
```bash
bundle exec fastlane validate
```

If this passes, you're fully wired up.

---

## Step 6: First Deploy

```bash
git add .
git commit -m "Add CI/CD pipeline"
git push origin main
```

Go to your GitHub repo → **Actions tab** — you'll see the workflow running.
It takes ~10–15 min on first run (downloading Godot + templates).
Subsequent runs take ~4–5 min (cached templates).

When it finishes, your `.aab` appears in Play Console → Internal Testing.

---

## Your Release Workflow From Now On

```bash
# Make changes to your game
git add .
git commit -m "Fix jump physics / add new character / etc"
git push origin main
# GitHub builds + deploys automatically. You're done.
```

To promote from Internal → Alpha → Production:
```bash
bundle exec fastlane promote_to_alpha
# test with alpha users
bundle exec fastlane promote_to_production
```

---

## Reskin Release Checklist

For each new theme, the only manual steps are:
- [ ] Swap assets in `assets/` folder
- [ ] Update `package_name` in `fastlane/Appfile`
- [ ] Create new app in Play Console (free, same $25 account)
- [ ] Create new service account access for the new app (Step 2 above, ~5 min)
- [ ] Add new `PLAY_STORE_JSON_KEY` secret to the new repo
- [ ] `git push` — CI handles the rest

---

## Troubleshooting

| Error | Fix |
|---|---|
| `Keystore not found` | Check KEYSTORE_BASE64 secret — re-encode and re-paste |
| `Google API 401` | Re-download the JSON key, re-add secret |
| `AAB not found` | Check export_presets.cfg has "Android" preset name matching the workflow |
| `Templates missing` | Clear GitHub Actions cache and re-run |
