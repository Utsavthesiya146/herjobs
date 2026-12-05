# HerJobs iOS — GitHub Actions thi App Store Publish Guide

Aapdo iOS Xcode project (`ios/HerJobs.xcodeproj`) GitHub Actions (`macos-15`) par automatic build thai ne direct **App Store Connect / TestFlight** ma upload thai sake che — Mac vagar!

---

## Step 1: Apple Developer Portal ma Bundle ID Register Karo
1. Open [Apple Developer — Identifiers](https://developer.apple.com/account/resources/identifiers/list)
2. `+` par click karo -> **App IDs** -> **App** -> **Continue**
3. **Description**: `HerJobs`
4. **Bundle ID (Explicit)**: `in.herjobs.app`
5. **Continue** -> **Register**

---

## Step 2: App Store Connect ma "New App" Form Fill Karo
Tamara screenshot ma khullela **New App** popup ma aa fill karo:
- **Platforms**: `iOS` (tick karo)
- **Name**: `HerJobs`
- **Primary Language**: `English (U.S.)` (athva `English (India)`)
- **Bundle ID**: `in.herjobs.app` (Step 1 ma banaveli select karo)
- **SKU**: `HERJOBS001`
- **User Access**: `Full Access`
- **Create** par click karo!

---

## Step 3: App Store Connect API Key (`.p8`) Banavo
1. App Store Connect ma top menu **Users and Access -> Integrations -> App Store Connect API** (Team Keys) par jao.
2. `+` (Generate API Key):
   - **Name**: `GitHub CI`
   - **Access**: `App Manager` (athva `Admin`)
3. Download karo `AuthKey_XXXXXX.p8` (ek j var download thay che — safe rakhjo!)
4. Aa 3 values note karo:
   - `APPSTORE_API_KEY_ID` (e.g. `ABC1234567`)
   - `APPSTORE_API_ISSUER_ID` (page na top par UUID)
   - `APPSTORE_API_PRIVATE_KEY` (`.p8` file Notepad ma kholi ne aakho text copy)

---

## Step 4: Apple Distribution Certificate (`.p12`) Windows Par Banavo
*(Jo tamari pase pehla thi Distribution `.p12` hoy to sidhi e use kari sako cho; nahi to Git Bash / PowerShell ma aa 2 step karo)*:

1. PowerShell ma CSR generate karo:
   ```powershell
   mkdir d:\HB\herjobs\ios-signing -Force
   & "C:\Program Files\Git\usr\bin\openssl.exe" genrsa -out d:\HB\herjobs\ios-signing\dist.key 2048
   & "C:\Program Files\Git\usr\bin\openssl.exe" req -new -key d:\HB\herjobs\ios-signing\dist.key -out d:\HB\herjobs\ios-signing\HerJobs.csr -subj "/CN=HerJobs Distribution/O=HerJobs/C=IN"
   ```
2. [Apple Developer — Certificates](https://developer.apple.com/account/resources/certificates/list) par `+` -> **Apple Distribution** -> `HerJobs.csr` upload karo -> download `distribution.cer` (`d:\HB\herjobs\ios-signing\distribution.cer` ma save karo).
3. `.p12` ane teno Base64 banavo:
   ```powershell
   & "C:\Program Files\Git\usr\bin\openssl.exe" x509 -in d:\HB\herjobs\ios-signing\distribution.cer -inform DER -out d:\HB\herjobs\ios-signing\dist.pem -outform PEM
   & "C:\Program Files\Git\usr\bin\openssl.exe" pkcs12 -export -out d:\HB\herjobs\ios-signing\dist.p12 -inkey d:\HB\herjobs\ios-signing\dist.key -in d:\HB\herjobs\ios-signing\dist.pem -passout pass:HerJobsP12!
   [Convert]::ToBase64String([IO.File]::ReadAllBytes("d:\HB\herjobs\ios-signing\dist.p12")) | Set-Clipboard
   ```
   *(Have Base64 clipboard ma copy thai gayo che!)*

---

## Step 5: GitHub Repository Secrets Add Karo
Tamara GitHub repo (`https://github.com/Utsavthesiya146/herjobs`) ma:
**Settings -> Secrets and variables -> Actions -> New repository secret**:

| Secret Name | Value |
|---|---|
| `APPLE_TEAM_ID` | Tamaro 10-character Apple Team ID (`developer.apple.com -> Membership details`) |
| `APPLE_DISTRIBUTION_P12_BASE64` | `dist.p12` no Base64 string |
| `APPLE_DISTRIBUTION_P12_PASSWORD` | `HerJobsP12!` *(athva tamaro `.p12` password)* |
| `APPSTORE_API_KEY_ID` | Step 3 no Key ID |
| `APPSTORE_API_ISSUER_ID` | Step 3 no Issuer ID |
| `APPSTORE_API_PRIVATE_KEY` | `.p8` file no aakho text (`-----BEGIN PRIVATE KEY----- ...`) |

---

## Step 6: Code GitHub Par Push Kari ne Workflow Run Karo
```powershell
cd d:\HB\herjobs
git init
git add .
git commit -m "HerJobs Android and iOS app"
git branch -M main
git remote add origin https://github.com/Utsavthesiya146/herjobs.git
git push -u origin main
```
*(Note: `.gitignore` ma badhi `.jks`, `.p8`, `.p12`, `.csr`, `KEYSTORE_CREDENTIALS.txt` files already excluded che — public repo ma koi secret nahi jay!)*

Push karya pachi:
1. GitHub ma **Actions** tab -> **Build & Publish iOS App to App Store Connect** -> **Run workflow**.
2. ~5–8 minutes ma `.ipa` build thai ne **direct App Store Connect (TestFlight / Build)** ma aavi jase!
3. Pachi App Store Connect ma tamari **HerJobs** app ma jai ne Screenshots, Description, Privacy Policy (`https://herjobs.in/privacy_policy`), build select kari **Add for Review -> Submit to App Review** kari dyo!

