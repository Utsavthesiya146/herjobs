# HerJobs Mobile App — Play Store & App Store Guide

This workspace contains the complete, live-synced **HerJobs** mobile applications for **Android** and **iOS**, connected directly to `https://herjobs.in/`. Every job post, category, employer profile, login session, and resume update on the website syncs in real time with the apps.

---

## 1. What Was Built

### Android (`android/` & `release-outputs/`)
- **Package ID**: `in.herjobs.app`
- **Target / Compile SDK**: Android 15 (API 35) — meets Google Play Store 2025/2026 target API requirements.
- **Min SDK**: Android 7.0 (API 24)
- **Play Store Bundle (`.aab`)**: `release-outputs/herjobs-release.aab` (signed & R8-minified)
- **Installable APK (`.apk`)**: `release-outputs/herjobs-release.apk` (signed & R8-minified, ready to test on any Android phone)
- **Play Store 512x512 Icon**: `release-outputs/playstore-icon-512.png`
- **Release Keystore**: `release-outputs/herjobs-release.jks` (credentials in `release-outputs/KEYSTORE_CREDENTIALS.txt`)

### iOS (`ios/`)
- **Bundle ID**: `in.herjobs.app`
- **Minimum iOS**: iOS 15.0 (iPhone & iPad)
- **Xcode Project**: `ios/HerJobs.xcodeproj`
- **App Store 1024x1024 Icon**: `release-outputs/appstore-icon-1024.png` (also embedded in `ios/HerJobs/Assets.xcassets/AppIcon.appiconset/`)
- **Cloud Build Configs**: `codemagic.yaml` and `.github/workflows/ios-appstore.yml`

### Native App Features (Both Android & iOS)
- **Live Real-Time Sync**: Loads `https://herjobs.in/` with persistent cookies and local storage so users stay logged in.
- **Native Bottom Navigation**: 5 synced tabs (**Home**, **Jobs**, **Categories**, **Resume**, **Account**).
- **Branded Splash Screen & Offline Fallback**: HerJobs pink (`#ED2D7B`) & white branding with automatic offline detection and retry.
- **File Upload & Download**: Supports resume/photo uploads (`<input type="file">`) and PDF/document downloads.
- **Smart Link Handling**: External links open in Chrome Custom Tabs / `SFSafariViewController`; `tel:`, `mailto:`, `whatsapp:`, and UPI links open in their native apps.
- **Pull-to-Refresh & Native Back/Swipe Navigation**.

---

## 2. Google Play Store Upload Steps (Android)

1. **Test first on your phone**: Copy `release-outputs/herjobs-release.apk` to an Android phone and install it to verify login, job browsing, and resume upload.
2. **Open [Google Play Console](https://play.google.com/console/)** and click **Create app**.
3. Fill in app details (Name: **HerJobs**, Default language: English, App, Free).
4. Under **Production -> Create new release**:
   - Opt in to **Play App Signing** (recommended).
   - Upload `release-outputs/herjobs-release.aab` (**do not** upload the `.apk` to Play Console — Play Store requires `.aab`).
5. Under **Store listing**:
   - Upload `release-outputs/playstore-icon-512.png` as the App Icon.
   - Add phone screenshots (at least 2) and a 1024x500 feature graphic.
   - Add your website's Privacy Policy URL (e.g., `https://herjobs.in/privacy-policy` or `https://herjobs.in/about` — make sure a clear Privacy Policy page is live on `herjobs.in`).
6. Complete **App content** (Privacy Policy, Data Safety, Content Rating, Target Audience) and submit for review.

> **Important**: Keep `release-outputs/herjobs-release.jks` and `KEYSTORE_CREDENTIALS.txt` backed up safely! All future updates (`versionCode` 2, 3, ...) must be signed with this same keystore.

---

## 3. Apple App Store Upload Steps (iOS)

> **Why `.ipa` cannot be compiled directly on Windows**: Apple requires macOS + Xcode (`xcodebuild`) to sign and compile iOS `.ipa` binaries. Your complete Xcode project (`ios/HerJobs.xcodeproj`) is ready to build on any Mac or cloud Mac CI.

### Option A: Using a Mac with Xcode
1. Copy the `ios/` folder to a Mac and open `ios/HerJobs.xcodeproj` in Xcode.
2. Select the **HerJobs** target -> **Signing & Capabilities**:
   - Choose your **Apple Developer Team** (paid Apple Developer Program account required for App Store).
   - Keep Bundle Identifier `in.herjobs.app` (or update it if needed).
3. Select destination **Any iOS Device (arm64)**.
4. Click **Product -> Archive**.
5. When Organizer opens, click **Distribute App -> App Store Connect -> Upload**.

### Option B: Without Owning a Mac (Cloud Build)
1. Push this repository to GitHub (private or public).
2. Connect it to **[Codemagic](https://codemagic.io/)** (uses the included `codemagic.yaml`) and link your App Store Connect API key — it will automatically build the signed `.ipa` and upload it to TestFlight / App Store Connect.
3. Alternatively, use the included `.github/workflows/ios-appstore.yml` on GitHub Actions (`macos-15` runner) to verify or archive builds in the cloud.

