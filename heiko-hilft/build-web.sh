#!/bin/sh
# SPDX-FileCopyrightText: 2026 Revolutec (Heiko Hilft)
#
# SPDX-License-Identifier: AGPL-3.0-or-later

# Baut FluffyChat-Web fuer chat.revolutec.de aus diesem Checkout nach build/web.
# Laeuft als root in docker.io/library/ubuntu:26.04 (im Cluster: Workflow
# build-fluffychat-web.yaml im Repo cryptomentor-de/k8s, Cluster-Runner + Kaniko).
# Ablauf wie das Upstream-Dockerfile, zusaetzlich Format-, Analyse- und Testlauf
# fuer den Heiko-Hilft-Patch (cmake/ninja/clang: native Build-Hooks, z. B. webcrypto,
# fuer flutter test). Danach: heiko-hilft/Dockerfile mit build/web als Kontext.
set -eu

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends curl wget git unzip xz-utils jq \
  build-essential pkg-config libssl-dev ca-certificates cmake ninja-build clang

YQ_VERSION=v4.40.5
YQ_SHA256=bccbf5ce1717ea5cec9662446b8bfa5863747ffb0a49a32e4c8dd23ada5c26fa
curl -fsSL -o /tmp/yq.tar.gz \
  "https://github.com/mikefarah/yq/releases/download/${YQ_VERSION}/yq_linux_amd64.tar.gz"
echo "${YQ_SHA256}  /tmp/yq.tar.gz" | sha256sum -c -
tar -xzf /tmp/yq.tar.gz -C /tmp ./yq_linux_amd64
mv /tmp/yq_linux_amd64 /usr/local/bin/yq

git config --global --add safe.directory '*'
FLUTTER_VERSION=$(jq -r .flutter .fvmrc)
git clone --depth 1 --branch "${FLUTTER_VERSION}" https://github.com/flutter/flutter.git /opt/flutter
export PATH="/opt/flutter/bin:${PATH}"
flutter --disable-analytics
flutter precache --web

curl -fsSL https://sh.rustup.rs | sh -s -- -y --profile minimal
export PATH="${HOME}/.cargo/bin:${PATH}"
rustup component add rust-src --toolchain nightly

flutter pub get
dart format --output=none --set-exit-if-changed \
  lib/utils/post_logout_redirect.dart lib/widgets/matrix.dart test/post_logout_redirect_test.dart \
  lib/config/setting_keys.dart lib/utils/show_update_snackbar.dart test/update_dialog_test.dart
flutter analyze
flutter test test/post_logout_redirect_test.dart test/update_dialog_test.dart

./scripts/prepare-web.sh
rm -f ./assets/vodozemac/.gitignore
# Ohne Source-Maps und ohne Wasm-Probelauf: beides braucht viel Speicher, im Cluster stehen
# dem Build gut 5 GiB zur Verfuegung (GitHub-Runner: 16 GiB).
flutter build web --dart-define=FLUTTER_WEB_CANVASKIT_URL=canvaskit/ --release --no-wasm-dry-run
