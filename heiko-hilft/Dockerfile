# SPDX-FileCopyrightText: 2026 Revolutec (Heiko Hilft)
#
# SPDX-License-Identifier: AGPL-3.0-or-later

# Laufzeit-Image fuer chat.revolutec.de. Die Web-Dateien baut vorher
# heiko-hilft/build-web.sh nach build/web; build/web ist der Build-Kontext.
# config.json kommt im Cluster aus einer ConfigMap. Basis-Image per Digest.
FROM docker.io/library/nginx:alpine@sha256:25a0ee122bb000ec1286aa01f6dd34c8e01fb1a2c730e723398c513093cdc2c8
RUN rm -rf /usr/share/nginx/html
COPY . /usr/share/nginx/html
