<!--
SPDX-FileCopyrightText: 2019-Present Christian Kußowski
SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat

SPDX-License-Identifier: AGPL-3.0-or-later
-->

## Änderungen gegenüber Upstream (Heiko Hilft)

Dieser Fork von [krille-chan/fluffychat](https://github.com/krille-chan/fluffychat) betreibt den Web-Client unter https://chat.revolutec.de. Er ist der nach AGPL-3.0 §13 angebotene Quellcode dieser Installation. Branch `heiko-hilft`, Basis Upstream-Tag `v2.11.6` (eingemergt, die Upstream-Historie bleibt erhalten). Lizenz unverändert (AGPL-3.0-or-later).

Änderungen:

1. **Weiterleitung nach dem Abmelden** (`lib/utils/post_logout_redirect.dart`, Aufruf in `lib/widgets/matrix.dart` im Logout-Listener): Meldet sich im Browser das letzte Konto ab (Einstellungen → Abmelden, Konto löschen, `/logout`, `/logoutall`, vom Server beendete Sitzung), leitet die App nach dem Löschen der lokalen Sitzung auf die Adresse aus dem neuen `config.json`-Schlüssel `postLogoutRedirectUrl` weiter, z. B. die Abmeldeseite des SSO-Anbieters. Nur im Web, nur absolute `https`-Adressen. Ohne den Schlüssel verhält sich die App wie Upstream. Die Datei wird beim Abmelden frisch gelesen, Änderungen wirken also auch in Browsern, die die App schon geöffnet hatten.
2. **Quellcode-Link** im Info-Dialog (`lib/config/app_config.dart`, `sourceCodeUrl`) zeigt auf diesen Fork.
3. **Build** (`heiko-hilft/build-web.sh`, `heiko-hilft/Dockerfile`): Format-Prüfung und Test des Patches, `flutter analyze`, `flutter build web` mit der Flutter-Version aus `.fvmrc`, danach ein nginx-Image mit `build/web`. Gebaut wird auf den Cluster-Runnern von `cryptomentor-de/k8s` (Workflow `build-fluffychat-web.yaml`, Image `rg.fr-par.scw.cloud/cryptomentor/fluffychat-web`). Die Upstream-Workflows sind in diesem Fork deaktiviert.
4. **Dependabot** (`.github/dependabot.yml`): nur Sicherheits-Updates, keine Versions-PRs.
5. **Kein Dialog „Update installiert“** (`lib/utils/show_update_snackbar.dart`, Schalter in `lib/config/setting_keys.dart`): Upstream zeigt nach jedem Versionswechsel einen Dialog mit Spenden- und Changelog-Knopf. Im Fork ist er standardmäßig aus; der neue `config.json`-Schlüssel `showUpdateDialog` (`true`) schaltet ihn wieder ein. Die zuletzt gesehene Version wird weiter gespeichert.

Beispiel `config.json`:

```json
{
  "applicationName": "Chat",
  "defaultHomeserver": "https://matrix.revolutec.de",
  "presetHomeserver": "matrix.revolutec.de",
  "postLogoutRedirectUrl": "https://login.heiko-hilft.de/abmelden"
}
```

Neues Upstream-Release nachziehen (Ablauf im Detail: `cryptomentor-de/k8s`, `docs/runbooks/fluffychat-fork.md`):

```sh
git remote add upstream https://github.com/krille-chan/fluffychat.git
git fetch upstream tag vX.Y.Z --no-tags
git checkout -b chore/upstream-vX.Y.Z origin/heiko-hilft
git merge --no-ff vX.Y.Z   # Konflikte meist in lib/widgets/matrix.dart, README.md, .github/dependabot.yml
# PR nach heiko-hilft, Merge als Merge-Commit (kein Squash, sonst geht die Upstream-Historie verloren)
```

Neue Upstream-Workflows nach dem Merge sofort deaktivieren (`gh workflow disable`), sie laufen sonst auf GitHub-Runnern.

<img src="https://raw.githubusercontent.com/krille-chan/fluffychat/refs/heads/main/assets/logo/img/banner.png">

[FluffyChat](https://fluffychat.im) is an open source, nonprofit and cute [[matrix](https://matrix.org)] client written in [Flutter](https://flutter.dev). The goal of the app is to create an easy to use instant messenger which is open source and accessible for everyone.

### Links:

- 🌐 [[Weblate] Translate FluffyChat into your language](https://hosted.weblate.org/projects/fluffychat/)
- 🌍 [[m] Join the community](https://matrix.to/#/#fluffy-space:matrix.org)
- 📰 [[Mastodon] Get updates on social media](https://troet.cafe/@krille)
- 💝 [[Liberapay] Support FluffyChat development](https://de.liberapay.com/KrilleChritzelius)

<a href='https://ko-fi.com/krille' target='_blank'><img height='36' style='border:0px;height:36px;' src='https://storage.ko-fi.com/cdn/kofi5.png?v=3' border='0' alt='Buy Me a Coffee at ko-fi.com' /></a>

### Screenshots:

<img src="https://github.com/krille-chan/fluffychat-website/blob/main/public/img/screenshot_mobile.png?raw=true" height="300">
<img src="https://github.com/krille-chan/fluffychat-website/blob/main/public/img/screenshot_desktop.png?raw=true" height="300">

# Features

- 📩 Send all kinds of messages, images and files
- 🤙 Video calls with Matrix RTC
- 🎙️ Voice messages
- 📍 Location sharing
- 🔔 Push notifications
- 💬 Unlimited private and public group chats
- 📣 Public channels with thousands of participants
- 🛠️ Feature rich group moderation including all matrix features
- 🔍 Discover and join public groups
- 🎨 Material You design
- 😄 Custom emotes and stickers
- 🌌 Spaces
- 🔐 End to end encryption
- 🔒 Encrypted chat backup
- 😀 Emoji verification & cross signing
... and much more.


# Installation

Please visit the website for installation instructions:

- https://fluffychat.im

# Configuration and Mobile Device Management (MDM)

FluffyChat supports configuration via MDM on Android&iOS (since v2.10.0) and via a config.json file on web. You can see the populated configuration for MDM on Android in this file under `/android/app/src/main/res/xml/app_restrictions.xml`.
An example configuration can be found in the `config.sample.json` file.

# How to build

1. To build FluffyChat you need [Flutter](https://flutter.dev) and [Rust](https://www.rust-lang.org/tools/install)

2. Clone the repo:
```
git clone https://github.com/krille-chan/fluffychat.git
cd fluffychat
```
3. Debug on your platform with: `flutter run`

### Web

* Execute once before run or build:
```bash
./scripts/prepare-web.sh # To install Vodozemac
```

* Optionally configure by serving a `config.json` at the same path as fluffychat.
  An example can be found at `config.sample.json`. All values there are optional.
  **Please only the values, you really need**. If you e.g. only want
  to change the default homeserver, then only modify the `defaultHomeserver` key.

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

* Also thanks to all translators and testers! With your help, fluffychat is now available in more than 12 languages.

* The Matrix Foundation for making and maintaining the [emoji translations](https://github.com/matrix-org/matrix-spec/blob/main/data-definitions/sas-emoji.json) used for emoji verification, licensed Apache 2.0

* Special thanks to MTRNord, Sorunome and Advocatux.