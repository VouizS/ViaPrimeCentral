import 'package:supabase_flutter/supabase_flutter.dart';

class ViaPrimeCentralBackend {
  ViaPrimeCentralBackend._();

  static const String projectUrl = String.fromEnvironment(
    'VIAPRIME_SUPABASE_URL',
  );

  static const String publishableKey = String.fromEnvironment(
    'VIAPRIME_SUPABASE_PUBLISHABLE_KEY',
  );

  static bool _ready = false;

  static bool get isConfigured =>
      projectUrl.trim().isNotEmpty && publishableKey.trim().isNotEmpty;

  static bool get isReady => _ready;

  static SupabaseClient? get client => _ready ? Supabase.instance.client : null;

  static Future<void> initialize() async {
    if (!isConfigured || _ready) {
      return;
    }

    try {
      await Supabase.initialize(
        url: projectUrl,
        publishableKey: publishableKey,
      );
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }
}
