# SPDX-FileCopyrightText: 2026 Revolutec (Heiko Hilft)
#
# SPDX-License-Identifier: AGPL-3.0-or-later

# Laufzeit-Image fuer chat.revolutec.de. Die Web-Dateien baut der Workflow
# .github/workflows/heiko-hilft-web.yaml vorher mit der Flutter-Version aus
# .tool_versions.yaml nach build/web; build/web ist der Build-Kontext (wie das
# Upstream-Dockerfile, aber ohne ungepinntes Flutter-Builder-Image).
# config.json kommt im Cluster aus einer ConfigMap. Basis-Image per Digest.
FROM docker.io/library/nginx:alpine@sha256:7fc0fb4af7bf006aeb31aea88069976060f8f0a0a86b667126742cc17f4e31ae
RUN rm -rf /usr/share/nginx/html
COPY . /usr/share/nginx/html
