# Project Review & Actionable Todo List

Generated from a review of the repository state on **2026-12-25** (`HEAD` at `605d4ed`).  
Current baseline: `python3 tests/test_design_parity.py` and `node tests/web_tests.js` both pass (`ALL_DESIGN_AND_UX_PARITY_CHECKS_PASSED`, `ALL_WEB_TESTS_PASSED`).

---

## P0 — Critical Bugs (Broken Web PWA Deployment & Offline Caching)

Two scripts loaded by [index.html](index.html) (`crypto-core.js` and `shared-helpers.js`) are missing from the service worker, GitHub Pages deploy, offline release zip, and CI checks:

- [x] **Add `crypto-core.js` and `shared-helpers.js` to [sw.js](sw.js)** `ASSETS` array so the Service Worker precaches all runtime scripts for 100% offline startup. (`7c72f50`)
- [x] **Bump `CACHE` version in [sw.js](sw.js)** (`ffg-v12` → `ffg-v13`) after updating `ASSETS`. (`7c72f50`)
- [x] **Copy `crypto-core.js` and `shared-helpers.js` in [.github/workflows/pages.yml](.github/workflows/pages.yml)** (line 30) so the live GitHub Pages site does not 404 on either script. (`9d6c713`)
- [x] **Copy and verify `crypto-core.js` and `shared-helpers.js` in [.github/workflows/release.yml](.github/workflows/release.yml)** (lines 36 & 45) so `Our-Family-Field-Guide-Web-Offline.zip` is complete and runnable offline. (`c6c6132`)
- [x] **Add `crypto-core.js` and `shared-helpers.js` to [.github/workflows/ci.yml](.github/workflows/ci.yml)** in both: (`cf66aed`)
  - the PR `sw.js` `CACHE` bump check (line 32), and
  - the `node --check` syntax verification step (line 52).

---

## P1 — CI & Automated Guardrails

- [x] **Add a parity check in [tests/test_design_parity.py](tests/test_design_parity.py)** verifying that every `<script src="...">` in [index.html](index.html) is listed in: (`8b3252d`)
  - `ASSETS` in [sw.js](sw.js),
  - the staging `cp` command in [.github/workflows/pages.yml](.github/workflows/pages.yml),
  - the staging `cp` and verification loop in [.github/workflows/release.yml](.github/workflows/release.yml), and
  - the `node --check` check in [.github/workflows/ci.yml](.github/workflows/ci.yml).
- [x] **Review region preset `lastVerified` freshness** in `shared/guide-data.json` — all 9 presets verified `2026-11-24` (31 days old).

---

## P2 — Native Platform Feature Parity (from Platform Matrix)

Currently, all 5 native apps are Developer Previews. They preserve backup compatibility, while the Web PWA remains the full-featured flagship:

- [ ] **Photo picker & management UI on native apps** (currently photos are preserved in backup state but there is no UI to view/add/remove them):
  - [x] macOS (`native/apple/`) — `PhotosSheetView` + `GuideStore` helpers (`2245ca8`, `cffe6cb`)
  - [x] iOS (`native/apple/`) — shared SwiftUI `PhotosSheetView` (`cffe6cb`)
  - [ ] Android (`native/android/`)
  - [ ] Windows (`native/windows/`)
  - [ ] Linux (`native/linux/`)
- [ ] **Standalone `.html` backup export on native apps** (all 5 cores now have standalone HTML builders; UI dialog wiring remains for Linux GTK, Windows WPF, and Android Compose):
  - [x] macOS & iOS (`native/apple/`) — `CryptoEngine.buildStandaloneBackupHtml` + `BackupSheetView` (`cab901a`)
  - [x] Linux core (`native/linux/crates/core/`) — `build_standalone_backup_html` (`c2deaf8`, GTK dialog wiring remaining)
  - [x] Windows core (`native/windows/FamilyGuide.Core/`) — `CryptoEngine.BuildStandaloneBackupHtml` (untested locally: no `dotnet` SDK; WPF wiring remaining)
  - [x] Android core (`native/android/.../core/`) — `CryptoEngine.buildStandaloneBackupHtml` (untested locally: Android SDK/Gradle; Compose wiring remaining)
- [ ] **Full print sheet parity on native apps** (Web's full sheets: Summary, ER, Caregiver, Cover, Money, Pro Finder, Full Guide, Recovery Cards).
  - [x] macOS & iOS (`native/apple/`) — `PrintSheetsView` + all 6 new exporters in `GuideStore.swift` (`7be7b3c`)
  - [x] Linux core (`native/linux/crates/core/`) — all 6 new exporters + `add_photo`/`rename_photo`/`delete_photo` (GTK UI wiring remaining)
  - [ ] Android, Windows

---

## P3 — Code Signing, Packaging & Distribution

- [ ] **macOS:** Developer ID signing + Apple notarization for `Our-Family-Field-Guide-macOS-arm64.dmg` (currently ad-hoc signed).
- [ ] **iOS:** Distribution/App Store or TestFlight packaging (currently ships as `Our-Family-Field-Guide-iOS-Xcode-Source.zip`).
- [ ] **Android:** Configure CI release keystore secrets so release tags always publish a signed APK instead of `-PREVIEW-debug.apk` (and evaluate Play Store / F-Droid distribution).
- [ ] **Windows:** Authenticode code signing for `Our-Family-Field-Guide-Windows-x64.exe` (currently unsigned).
- [ ] **Linux:** Evaluate Flatpak / AppImage / distro packaging alongside the current `.tar.gz` bundle (Ubuntu 24.04+, `glibc 2.39+`, `GTK 4.12+`).

---

## P4 — Security Hardening & Polish

- [x] **Review CSP `style-src 'self' 'unsafe-inline'` in [index.html](index.html)** — migrated all 51 inline `style=` attributes in `app.js` into utility classes in [styles.css](styles.css) (including `.phase-hidden{display:none}`), tightened CSP to `style-src 'self'`, and bumped `sw.js` cache to `ffg-v14`. (`standalone.js` intentionally retains embedded inline styles for self-contained offline `.html` exports.)
- [x] **Verify standalone `.html` backup export** in [standalone.js](standalone.js) — confirmed `CRYPTO_CORE_SRC` mirrors `crypto-core.js` inline for self-contained offline backups.
- [x] **Check clean working tree hygiene** — verified `.gitignore` properly excludes `shared/__pycache__/`, `.build/`, `native/android/.gradle/`, `native/apple/.build/`, `*.app/`, `native/linux/target/`, `.DS_Store`, and `.vscode/`.
