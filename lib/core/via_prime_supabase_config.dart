class ViaPrimeSupabaseConfig {
  const ViaPrimeSupabaseConfig._();

  static const String url = String.fromEnvironment('VIAPRIME_SUPABASE_URL');
  static const String publishableKey = String.fromEnvironment(
    'VIAPRIME_SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get isConfigured {
    return url.trim().isNotEmpty && publishableKey.trim().isNotEmpty;
  }

  static Map<String, String> get maskedDebugInfo {
    return {
      'configured': isConfigured ? 'true' : 'false',
      'source': 'build_time',
    };
  }
}
