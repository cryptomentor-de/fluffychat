// SPDX-FileCopyrightText: 2026 Revolutec (Heiko Hilft)
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/utils/post_logout_redirect.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PostLogoutRedirect.parseUrl', () {
    test('accepts absolute https URLs', () {
      expect(
        PostLogoutRedirect.parseUrl(' https://login.example.org/abmelden '),
        Uri.parse('https://login.example.org/abmelden'),
      );
    });

    test('rejects empty, non-string and non-https values', () {
      for (final value in <Object?>[
        null,
        '',
        '   ',
        42,
        true,
        'http://login.example.org/abmelden',
        'javascript:alert(1)',
        '/abmelden',
        'https://',
        'https://user:pw@login.example.org/abmelden',
      ]) {
        expect(PostLogoutRedirect.parseUrl(value), isNull, reason: '$value');
      }
    });
  });

  group('PostLogoutRedirect.fromConfigJson', () {
    test('reads postLogoutRedirectUrl', () {
      expect(
        PostLogoutRedirect.fromConfigJson(
          '{"applicationName": "Chat", '
          '"postLogoutRedirectUrl": "https://login.example.org/abmelden"}',
        ),
        Uri.parse('https://login.example.org/abmelden'),
      );
    });

    test('keeps upstream behaviour without the key', () {
      expect(
        PostLogoutRedirect.fromConfigJson('{"applicationName": "Chat"}'),
        isNull,
      );
      expect(PostLogoutRedirect.fromConfigJson('not json'), isNull);
      expect(PostLogoutRedirect.fromConfigJson('[]'), isNull);
    });
  });
}
