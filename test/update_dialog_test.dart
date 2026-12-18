// SPDX-FileCopyrightText: 2026 Revolutec (Heiko Hilft)
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/utils/show_update_snackbar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    PackageInfo.setMockInitialValues(
      appName: 'FluffyChat',
      packageName: 'chat.fluffy.fluffychat',
      version: '2.11.6',
      buildNumber: '1',
      buildSignature: '',
    );
    SharedPreferences.setMockInitialValues({});
    await AppSettings.init(loadWebConfigFile: false);
  });

  Future<void> runUpdateDialog(WidgetTester tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() => UpdateNotifier.showUpdateDialog(context));
    await tester.pump();
  }

  testWidgets('no update dialog after a version change by default', (
    tester,
  ) async {
    await AppSettings.store.remove(AppSettings.showUpdateDialog.key);
    await AppSettings.store.setString(UpdateNotifier.versionStoreKey, '2.9.0');

    await runUpdateDialog(tester);

    expect(AppSettings.showUpdateDialog.value, isFalse);
    expect(find.byType(AlertDialog), findsNothing);
    expect(
      AppSettings.store.getString(UpdateNotifier.versionStoreKey),
      '2.11.6',
    );
  });

  testWidgets('update dialog shows when switched on', (tester) async {
    await AppSettings.showUpdateDialog.setItem(true);
    await AppSettings.store.setString(UpdateNotifier.versionStoreKey, '2.9.0');

    await runUpdateDialog(tester);

    expect(find.byType(AlertDialog), findsOneWidget);
    await AppSettings.store.remove(AppSettings.showUpdateDialog.key);
  });
}
