import 'package:supabase_flutter/supabase_flutter.dart';

import 'via_prime_connection_state.dart';
import 'via_prime_supabase_config.dart';

class ViaPrimeSupabaseCore {
  ViaPrimeSupabaseCore._();

  static bool _initialized = false;

  static ViaPrimeConnectionState get state {
    if (!ViaPrimeSupabaseConfig.isConfigured) {
      return ViaPrimeConnectionState.waitingConfiguration;
    }
    return ViaPrimeConnectionState.ready;
  }

  static Future<ViaPrimeConnectionState> initialize() async {
    if (!ViaPrimeSupabaseConfig.isConfigured) {
      return ViaPrimeConnectionState.waitingConfiguration;
    }
    if (_initialized) return ViaPrimeConnectionState.ready;

    await Supabase.initialize(
      url: ViaPrimeSupabaseConfig.url,
      anonKey: ViaPrimeSupabaseConfig.publishableKey,
    );

    _initialized = true;
    return ViaPrimeConnectionState.ready;
  }

  static SupabaseClient? tryClient() {
    if (!_initialized) return null;
    return Supabase.instance.client;
  }
}
