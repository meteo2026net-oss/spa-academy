# Android production release signing

The normal CI artifact is a **debug APK**. A production release must be signed with an upload/release key owned by the project maintainer. Never commit the keystore or passwords and never send them in chat.

## 1. Create a private upload key on your own Windows computer

Install JDK 17, open PowerShell, and run:

```powershell
keytool -genkeypair -v -keystore spa-academy-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias spa-academy
```

Keep the keystore file and both passwords in a secure backup. Losing the key can prevent updates to an app distributed outside Google Play. For Google Play, follow Play App Signing and retain the upload key safely.

## 2. Add GitHub Actions repository secrets

Open **Settings → Secrets and variables → Actions → New repository secret** in this repository. Add:

- `ANDROID_KEYSTORE_BASE64`: Base64 encoding of the complete `spa-academy-upload.jks` file. In PowerShell: `[Convert]::ToBase64String([IO.File]::ReadAllBytes(".\spa-academy-upload.jks"))`. Paste the output directly into the secret field.
- `ANDROID_KEY_ALIAS`: `spa-academy` (or the alias you chose).
- `ANDROID_KEY_PASSWORD`: the key password you chose.
- `ANDROID_STORE_PASSWORD`: the keystore password you chose.

Do not put any of these values in repository files, issues, or chat messages.

## 3. Build the signed release

Open **Actions → Android signed release → Run workflow**. The workflow runs analysis and widget tests, creates a signed release APK and Google Play App Bundle (AAB), and uploads both in the `spa-academy-signed-release-packages` artifact. Pushing a version tag such as `v1.0.0` also creates a GitHub Release with both the APK and AAB attached.

The workflow deliberately fails if signing secrets are missing. It never silently substitutes a debug key for a production signing key.

## Current limitation

A signed release cannot be generated until the repository owner adds the four secrets above. The existing debug APK remains available from the Flutter checks workflow, but it is not a production-signed release.
