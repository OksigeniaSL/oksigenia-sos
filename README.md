# Pultsar SOS 🏔️ v4.4.2 "Field"

**The Ultimate Outdoor Guardian | FOSS | Privacy-First | Autonomous**

![Pultsar SOS](metadata/en-US/images/featureGraphic.jpg)

<p align="center">
  <a href="https://f-droid.org/packages/com.oksigenia.oksigenia_sos">
    <img src="https://fdroid.gitlab.io/artwork/badge/get-it-on.png" height="89" align="middle" alt="Get it on F-Droid">
  </a>
  <a href="https://apt.izzysoft.de/packages/com.oksigenia.oksigenia_sos">
    <img src="https://gitlab.com/IzzyOnDroid/repo/-/raw/master/assets/IzzyOnDroidButtonGreyBorder_nofont.png" height="60" align="middle" alt="Get it on IzzyOnDroid">
  </a>
</p>

<p align="center"><sub>Same developer signature on F-Droid, IzzyOnDroid and GitHub — install from any source, update from any other.</sub></p>

---

## 🦅 Why Pultsar SOS?

When you are alone in the mountains, technology is your last line of defense. Most safety apps rely on internet connection, proprietary servers, or paid subscriptions. **Pultsar SOS is different.**

It is an **autonomous bio-telemetry system** designed to detect life-threatening situations (severe falls or prolonged unconsciousness) and automatically trigger a rescue protocol using pure SMS.

* **No Servers:** Your data never leaves your phone.
* **No Internet:** Works via GSM/SMS (2G/3G/4G/5G).
* **No Accounts:** Install, configure, and you are protected.

---

## 📸 Visual Tour

The interface is designed for high-stress situations. High contrast, large touch targets for gloved hands, and clear status indicators.

| **Flight Deck** | **Activity Profiles** | **Configuration** | **Live Tracking** |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/main_en.jpg" width="180" /> | <img src="screenshots/profile_en.jpg" width="180" /> | <img src="screenshots/settings_en.jpg" width="180" /> | <img src="screenshots/tracking_en.jpg" width="180" /> |
| *Profile hero & real-time telemetry* | *8 sport presets tune Smart Sentinel* | *Contacts, message & profile* | *Periodic check-ins with "I'm OK"* |

| **Fall Detected** | **Inactivity Alert** | **Alert Sent** | **SMS Payload** |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/impact_en.jpg" width="180" /> | <img src="screenshots/inactivity_en.jpg" width="180" /> | <img src="screenshots/sent_en.jpg" width="180" /> | <img src="screenshots/sms_sos_en.png" width="180" /> |
| *30s countdown before SMS* | *Triggered by lack of motion* | *Confirmation screen* | *Direct GPS coordinates* |

| **Test Mode** | **Localization** |
|:---:|:---:|
| <img src="screenshots/main_testmode_en.jpg" width="180" /> | <img src="screenshots/lang_en.jpg" width="180" /> |
| *Safe testing environment* | *11 native languages* |

---

## What's New in v4.4.2: a new name

- **Oksigenia SOS is now Pultsar SOS.** Same app, same features, same signing key: it updates over the previous version and keeps your contacts and settings.
- **The SMS.** The SOS now starts with "SOS PULTSAR", and the follow-up and tracking messages carry the new name too. Tell your contacts, so they recognise it.
- **The menu** no longer has the donation and social media links.

---

## What's New in v4.4.1: cancelling an SOS that could not leave stops it for good

- **Cancelling.** An SOS that cannot be sent (no coverage) is queued and retried for up to 4 hours. Holding CANCEL on its alarm screen did not empty that queue, so the SOS could reach your contacts when coverage came back, after you had cancelled it. Now cancelling empties it.
- After an SOS that did leave, the contacts it has not reached yet are still retried, as before.

Same signing key, updates cleanly.

---

## What's New in v4.4.0: lighter on the battery, heard in total silence, and a record mode

- **Battery.** With the screen off the app no longer keeps the GPS and a second motion sensor running, and with only the inactivity alert it listens ten times less often. Measured on a Pixel: from 22 % to 16 % of a CPU core with falls armed, 1.9 % with inactivity alone.
- **Do Not Disturb in total silence.** Home warns you; during an alarm the torch flashes, and on Android 14 and earlier the alarm gets through if you grant Do Not Disturb access.
- **Record mode (beta, off by default).** It notes every knock over 4 G and, in Paragliding, the phases of each flight, to tune fall detection with real data. It never sounds; "Share log" sends the recordings.
- **Staying alive.** Advice and a button for your phone's brand so it does not close the app, and a warning if Android may pause it after months unused.
- **The last SMS.** The last SMS before the battery dies leaves at 8 %, also with the app closed. After a reboot during an alarm, the countdown starts again in full.
- **Plain words.** A status band says what is protecting you.
- **Beacon.** After an SOS that left with no GPS position, a later SOS could be followed by that earlier position sent again as a "follow-up". It no longer is.

One new permission, used only if you grant it: Do Not Disturb access (Android 14 and earlier). Same signing key, updates cleanly.

---

## Earlier versions

Every release, with its notes and APKs: **[Releases](https://github.com/Pultsar/oksigenia-sos/releases)**.

---

## 🧠 Core Features

| Feature | Technical Detail |
|:---|:---|
| **📊 Live Telemetry** | The footer displays real-time sensor data. **G-Force Meter** visualizes acceleration vector sum. **Battery** monitoring triggers an emergency "Dying Gasp" SMS at <5%. |
| **📐 Vector Physics** | **3D Vector Magnitude Calculation** ($\sqrt{x^2+y^2+z^2}$). Smart Sentinel filters walking, running, and cycling as false positives before triggering. |
| **🛡️ Permission Semaphores** | Instantly shows if you are safe. **Green:** Systems Go. **Red:** Critical permission missing. Tapping guides you to the specific Android setting. |
| **🌑 Dictatorship of Dark Mode** | Enforced pure dark theme (OLED friendly). Preserves night vision and maximizes battery life. |
| **🧟 Inactivity Monitor** | Runs fully in the background. Tracks micro-movements even with the screen off. Configurable timeout (hours). |
| **🪫 Dying Gasp** | At battery <5%, automatically sends an SMS with last known GPS coordinates before power death. |

---

## ⚠️ Critical Configuration

These settings are **required** for Pultsar SOS to function reliably in the field. The app will not allow monitoring to start until they are configured.

### 🔋 1. Battery Optimization — Unrestricted (Mandatory)
* **Why?** Android kills background processes to save power. Without this, the Sentinel dies after a few hours of inactivity.
* **How:** Long press App Icon → **App Info** → **Battery** → Select **"Unrestricted"** (or "Don't optimize").
* The monitoring toggle will not activate until this is set. Tapping the battery icon opens the correct setting directly.

### 📺 2. Full-Screen Notifications — Allow (Mandatory on Android 14+)
* **Why?** Required for the alarm to appear on top of the lock screen without manual unlock.
* **How:** Go to **Settings → Apps → Pultsar SOS → Full-screen notifications** → Enable.
* Without this, the alarm audio still plays but the screen does not wake automatically.

### 🛡️ 3. Allow "Restricted Settings" (Android 13+)
* **Why?** Android blocks apps from sending SMS automatically. You must authorize Pultsar SOS manually.
* **How:** Go to **Settings → Apps → Pultsar SOS** → Tap **three dots (⋮)** → **"Allow restricted settings"**.

### 📨 4. SMS message limit — high enough for your SOS (LineageOS and others)
* **Why?** Android counts every SMS part an app sends; past a per-app limit it holds the rest behind an "Allow / Deny" dialog that never times out. If you can't tap it, part of your SOS never leaves. The default (30) is plenty, but LineageOS lets you lower it, down to "Always confirm".
* **How:** On LineageOS: **Trust → SMS message limit** → pick at least what the app asks for, then **restart the phone** to be sure: on some phones (GrapheneOS, for one) the change only takes effect after a restart.
* The app checks this for you: if your SOS doesn't fit, a red banner on the home screen tells you how many SMS it needs.

---

## 🌍 Global Availability

Pultsar SOS is fully localized in 11 languages:
* 🇬🇧 English
* 🇪🇸 Español
* 🇮🇹 Italiano
* 🇫🇷 Français
* 🇩🇪 Deutsch
* 🇵🇹 Português
* 🇳🇱 Nederlands
* 🇸🇪 Svenska
* 🇵🇱 Polski
* 🇷🇺 Русский
* 🇳🇴 Norsk Bokmål

---

## 🛠️ Build & Contribute

We believe safety tools should be open and auditable.

### 📦 Download
Get the latest signed APKs from the **[Releases Section](https://github.com/Pultsar/oksigenia-sos/releases)**.

### 💻 Build from Source
Requirements: **Flutter 3.47.9** (exact version — required for Reproducible Builds)

```bash
git clone https://github.com/Pultsar/oksigenia-sos.git
cd oksigenia-sos
flutter pub get
# Note: You need your own key.properties for release builds
flutter build apk --release --split-per-abi
```

### 🧠 How fall detection works

The Smart Sentinel's design and every tuning parameter — the two-stage detector,
the cadence-CV rhythm check, the per-profile thresholds, the device-specific
findings, the Smart Beacon and the honestly stated limitations — are documented in
**[`FALL_DETECTION.md`](FALL_DETECTION.md)**, with the literature and the FOSS
references it builds on.

---

## 💚 Support the Project

Pultsar SOS is free and open source, with no ads, no accounts and no tracking. The best help: report bugs and false alarms in the **[issues](https://github.com/Pultsar/oksigenia-sos/issues)**, send a field log from the app ("Share log") when something goes wrong, and help with the translations.
