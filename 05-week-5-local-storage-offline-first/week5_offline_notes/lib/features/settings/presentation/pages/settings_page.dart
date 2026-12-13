import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/format.dart';
import '../../../../core/providers.dart';
import '../../../../routes.dart';
import '../providers/settings_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final darkAsync = ref.watch(darkModeProvider);
    final lastOpened = ref.watch(lastOpenedProvider);
    final forceOffline = ref.watch(forceOfflineProvider);
    final canTestMonitoring =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.notes),
        ),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Mode gelap'),
            subtitle: const Text('Disimpan di SharedPreferences'),
            value: darkAsync.value ?? false,
            onChanged: darkAsync.isLoading
                ? null
                : (_) => ref.read(darkModeProvider.notifier).toggle(),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Terakhir dibuka'),
            subtitle: Text(
              lastOpened.when(
                loading: () => '…',
                error: (_, _) => 'Tidak tersedia',
                data: formatIsoLabel,
              ),
            ),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Mode offline (simulasi)'),
            subtitle: const Text(
              'Matikan jaringan aplikasi secara deterministik: '
              'refresh posts & sinkronisasi ditunda, '
              'baca/tulis catatan tetap berfungsi.',
            ),
            value: forceOffline,
            onChanged: (_) => ref.read(forceOfflineProvider.notifier).toggle(),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Aplikasi ini offline-first: semua catatan tersimpan di SQLite '
              'lokal (sqflite) dan tetap dapat dibaca/ditulis tanpa internet.',
              style: TextStyle(fontSize: 12),
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Uji monitoring (beta)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              canTestMonitoring
                  ? 'Hanya tersedia di Android. Event Analytics hanya berisi '
                        'nama event dan parameter screen_name; error Crashlytics '
                        'hanya berisi jejak teknis tanpa data pribadi.'
                  : 'Hanya tersedia di Android.',
              style: const TextStyle(fontSize: 12),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.tonal(
                  key: const ValueKey('monitoring-analytics-beta-feedback'),
                  onPressed: canTestMonitoring
                      ? () async {
                          await FirebaseAnalytics.instance.logEvent(
                            name: 'beta_feedback_sent',
                            parameters: const <String, Object>{
                              'screen_name': 'settings',
                            },
                          );
                        }
                      : null,
                  child: const Text('Kirim event Analytics beta_feedback_sent'),
                ),
                const SizedBox(height: 8),
                FilledButton.tonal(
                  key: const ValueKey('monitoring-crashlytics-non-fatal'),
                  onPressed: canTestMonitoring
                      ? () async {
                          await FirebaseCrashlytics.instance.recordError(
                            StateError('Uji error non-fatal Crashlytics'),
                            StackTrace.current,
                            reason: 'beta_monitoring_test',
                          );
                        }
                      : null,
                  child: const Text('Kirim error non-fatal Crashlytics'),
                ),
                const SizedBox(height: 8),
                FilledButton.tonal(
                  key: const ValueKey('monitoring-crashlytics-fatal'),
                  onPressed: canTestMonitoring
                      ? () {
                          FirebaseCrashlytics.instance.crash();
                        }
                      : null,
                  child: const Text('Crash fatal uji (Crashlytics)'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
