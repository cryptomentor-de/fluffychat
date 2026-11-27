// SPDX-FileCopyrightText: 2026 Revolutec (Heiko Hilft)
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:matrix/matrix_api_lite/utils/logs.dart';
import 'package:universal_html/html.dart' as html;

/// Heiko-Hilft-Erweiterung: leitet den Browser nach dem Abmelden des letzten
/// Kontos auf eine konfigurierte Adresse weiter (z. B. die Abmeldeseite des
/// SSO-Anbieters), damit auch die Single-Sign-On-Sitzung endet.
///
/// Konfiguration ueber den Schluessel `postLogoutRedirectUrl` in der
/// `config.json` neben den Web-Dateien. Fehlt der Schluessel oder ist er leer
/// oder keine https-Adresse, bleibt es beim Upstream-Verhalten.
///
/// Bewusst kein [AppSettings]-Eintrag: dort uebernimmt FluffyChat Werte aus
/// der config.json nur einmalig in den localStorage, spaetere Aenderungen der
/// Adresse erreichten bestehende Browser nicht. Die Datei wird deshalb beim
/// Abmelden frisch gelesen.
abstract class PostLogoutRedirect {
  static const String configKey = 'postLogoutRedirectUrl';

  /// Liefert die Zieladresse, wenn [value] eine absolute https-Adresse mit
  /// Host und ohne Zugangsdaten ist, sonst `null`.
  static Uri? parseUrl(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;
    if (uri.scheme != 'https' || uri.host.isEmpty || uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri;
  }

  /// Liest die Zieladresse aus dem Inhalt einer config.json.
  static Uri? fromConfigJson(String configJson) {
    try {
      final decoded = json.decode(configJson);
      if (decoded is! Map<String, Object?>) return null;
      return parseUrl(decoded[configKey]);
    } on FormatException catch (_) {
      return null;
    }
  }

  /// Wartet auf [pendingCleanup] (lokale Aufraeumarbeiten nach dem Logout),
  /// liest die config.json und leitet weiter. Nur im Web.
  static Future<void> redirectIfConfigured({
    Future<void>? pendingCleanup,
    http.Client? httpClient,
  }) async {
    if (!kIsWeb) return;
    try {
      await pendingCleanup;
    } catch (e, s) {
      Logs().w('[PostLogoutRedirect] Cleanup failed', e, s);
    }
    final client = httpClient ?? http.Client();
    Uri? target;
    try {
      // Zeitstempel gegen zwischengespeicherte alte Fassungen der Datei.
      final response = await client.get(
        Uri.parse('config.json').replace(
          queryParameters: {'t': '${DateTime.now().millisecondsSinceEpoch}'},
        ),
      );
      if (response.statusCode != 200) return;
      target = fromConfigJson(utf8.decode(response.bodyBytes));
    } catch (e) {
      Logs().v('[PostLogoutRedirect] config.json not readable', e);
      return;
    } finally {
      if (httpClient == null) client.close();
    }
    if (target == null) return;
    Logs().i('[PostLogoutRedirect] Redirecting to $target');
    html.window.location.assign(target.toString());
  }
}
