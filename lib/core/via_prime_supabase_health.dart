import 'via_prime_connection_state.dart';
import 'via_prime_supabase_config.dart';

class ViaPrimeSupabaseHealth {
  const ViaPrimeSupabaseHealth._();

  static ViaPrimeConnectionState get currentState {
    if (!ViaPrimeSupabaseConfig.isConfigured) {
      return ViaPrimeConnectionState.waitingConfiguration;
    }
    return ViaPrimeConnectionState.ready;
  }

  static bool get isReadyForRemoteData {
    return currentState == ViaPrimeConnectionState.ready;
  }

  static Map<String, Object> internalSnapshot() {
    return {
      'configured': ViaPrimeSupabaseConfig.isConfigured,
      'state': currentState.name,
      'role': 'fleet_admin',
      'visible_to_user': false,
    };
  }
}
