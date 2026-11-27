<!--
SPDX-FileCopyrightText: 2019-Present Christian Kußowski
SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat

SPDX-License-Identifier: AGPL-3.0-or-later
-->

## Änderungen gegenüber Upstream (Heiko Hilft)

Dieser Fork von [krille-chan/fluffychat](https://github.com/krille-chan/fluffychat) betreibt den Web-Client unter https://chat.revolutec.de. Er ist der nach AGPL-3.0 §13 angebotene Quellcode dieser Installation. Branch `heiko-hilft`, Basis Upstream-Tag `v2.9.0`. Lizenz unverändert (AGPL-3.0-or-later).

Änderungen:

1. **Weiterleitung nach dem Abmelden** (`lib/utils/post_logout_redirect.dart`, Aufruf in `lib/widgets/matrix.dart` im Logout-Listener): Meldet sich im Browser das letzte Konto ab (Einstellungen → Abmelden, Konto löschen, `/logout`, `/logoutall`, vom Server beendete Sitzung), leitet die App nach dem Löschen der lokalen Sitzung auf die Adresse aus dem neuen `config.json`-Schlüssel `postLogoutRedirectUrl` weiter, z. B. die Abmeldeseite des SSO-Anbieters. Nur im Web, nur absolute `https`-Adressen. Ohne den Schlüssel verhält sich die App wie Upstream. Die Datei wird beim Abmelden frisch gelesen, Änderungen wirken also auch in Browsern, die die App schon geöffnet hatten.
2. **Quellcode-Link** im Info-Dialog (`lib/config/app_config.dart`, `sourceCodeUrl`) zeigt auf diesen Fork.
3. **Build** (`.github/workflows/heiko-hilft-web.yaml`, `heiko-hilft/Dockerfile`): `flutter analyze`, Test, `flutter build web` mit der Flutter-Version aus `.tool_versions.yaml`, Image nach `ghcr.io/cryptomentor-de/fluffychat`.

Beispiel `config.json`:

```json
{
  "applicationName": "Chat",
  "defaultHomeserver": "https://matrix.revolutec.de",
  "presetHomeserver": "matrix.revolutec.de",
  "postLogoutRedirectUrl": "https://login.heiko-hilft.de/abmelden"
}
```

Neues Upstream-Release nachziehen:

```sh
git fetch upstream --tags
git checkout -b heiko-hilft-vX.Y.Z vX.Y.Z
git cherry-pick v2.9.0..heiko-hilft   # bzw. die Basis des letzten Stands
# Konflikte lösen (meist nur lib/widgets/matrix.dart), danach
git push origin heiko-hilft-vX.Y.Z:heiko-hilft --force-with-lease
git tag vX.Y.Z-hh.1 && git push origin vX.Y.Z-hh.1
```

Der Workflow baut das Image. Den Digest aus der Zusammenfassung des Workflow-Laufs in `cryptomentor-de/k8s`, `apps/matrix/03-fluffychat-web.yaml` eintragen.

![Screenshot](https://github.com/krille-chan/fluffychat/blob/main/assets/banner_transparent.png?raw=true)

[FluffyChat](https://fluffy.chat) is an open source, nonprofit and cute [[matrix](https://matrix.org)] client written in [Flutter](https://flutter.dev). The goal of the app is to create an easy to use instant messenger which is open source and accessible for everyone.

### Links:

- 🌐 [[Weblate] Translate FluffyChat into your language](https://hosted.weblate.org/projects/fluffychat/)
- 🌍 [[m] Join the community](https://matrix.to/#/#fluffy-space:matrix.org)
- 📰 [[Mastodon] Get updates on social media](https://troet.cafe/@krille)
- 💝 [[Liberapay] Support FluffyChat development](https://de.liberapay.com/KrilleChritzelius)

<a href='https://ko-fi.com/C1C86VN53' target='_blank'><img height='36' style='border:0px;height:36px;' src='https://storage.ko-fi.com/cdn/kofi5.png?v=3' border='0' alt='Buy Me a Coffee at ko-fi.com' /></a>

### Screenshots:

<img src="https://github.com/krille-chan/fluffychat-website/blob/main/src/assets/screenshots/mobile.png?raw=true" height="300">
<img src="https://github.com/krille-chan/fluffychat-website/blob/main/src/assets/screenshots/desktop.png?raw=true" height="300">

# Features

- 📩 Send all kinds of messages, images and files
- 🎙️ Voice messages
- 📍 Location sharing
- 🔔 Push notifications
- 💬 Unlimited private and public group chats
- 📣 Public channels with thousands of participants
- 🛠️ Feature rich group moderation including all matrix features
- 🔍 Discover and join public groups
- 🌙 Dark mode
- 🎨 Material You design
- 📟 Hides complexity of Matrix IDs behind simple QR codes
- 😄 Custom emotes and stickers
- 🌌 Spaces
- 🔄 Compatible with Element, Nheko, NeoChat and all other Matrix apps
- 🔐 End to end encryption
- 🔒 Encrypted chat backup
- 😀 Emoji verification & cross signing

... and much more.


# Installation

Please visit the website for installation instructions:

- https://fluffy.chat

# How to build

1. To build FluffyChat you need [Flutter](https://flutter.dev) and [Rust](https://www.rust-lang.org/tools/install)

2. Clone the repo:
```
git clone https://github.com/krille-chan/fluffychat.git
cd fluffychat
```
3. Choose your target platform below and enable support for it.
3.1 If you want, enable Googles Firebase Cloud Messaging:

`./scripts/add-firebase-messaging.sh`

4. Debug with: `flutter run`

### Android

* Build with: `flutter build apk`

### iOS / iPadOS

* Have a Mac with Xcode installed, and set up for Xcode-managed app signing
* If you want automatic app installation to connected devices, make sure you have Apple Configurator installed, with the Automation Tools (`cfgutil`) enabled
* Set a few environment variables
    * FLUFFYCHAT_NEW_TEAM: the Apple Developer team that your certificates should live under
    * FLUFFYCHAT_NEW_GROUP: the group you want App IDs and such to live under (ie: com.example.fluffychat)
    * FLUFFYCHAT_INSTALL_IPA: set to `1` if you want the IPA to be deployed to connected devices after building, otherwise unset
* Run `./scripts/build-ios.sh`

### Web

* Build with:
```bash
./scripts/prepare-web.sh # To install Vodozemac
flutter build web --release
```

* Optionally configure by serving a `config.json` at the same path as fluffychat.
  An example can be found at `config.sample.json`. All values there are optional.
  **Please only the values, you really need**. If you e.g. only want
  to change the default homeserver, then only modify the `defaultHomeserver` key.

### Desktop (Linux, Windows, macOS)

* Enable Desktop support in Flutter: https://flutter.dev/desktop

#### Install custom dependencies (Linux)

```bash
sudo apt install libjsoncpp1 libsecret-1-dev libsecret-1-0 librhash0 libwebkit2gtk-4.0-dev lld
```

* Build with one of these:
```bash
flutter build linux --release
flutter build windows --release
flutter build macos --release
```

## How to run integration tests

You need to have docker installed locally! Run the preparation script before every test run:

```sh
./scripts/prepare_integration_test.sh
```

Then run all tests with:

```sh
flutter test integration_test/mobile_test.dart
```


# Special thanks

* <a href="https://github.com/fabiyamada">Fabiyamada</a> is a graphics designer and has made the fluffychat logo and the banner. Big thanks for her great designs.

* <a href="https://github.com/advocatux">Advocatux</a> has made the Spanish translation with great love and care. He always stands by my side and supports my work with great commitment.

* Thanks to MTRNord and Sorunome for developing.

* Also thanks to all translators and testers! With your help, fluffychat is now available in more than 12 languages.

* <a href="https://github.com/madsrh/WoodenBeaver">WoodenBeaver</a> sound theme for the notification sound.

* The Matrix Foundation for making and maintaining the [emoji translations](https://github.com/matrix-org/matrix-spec/blob/main/data-definitions/sas-emoji.json) used for emoji verification, licensed Apache 2.0
