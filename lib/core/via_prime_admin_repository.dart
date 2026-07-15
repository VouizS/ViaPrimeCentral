import 'package:supabase_flutter/supabase_flutter.dart';
import 'via_prime_admin_profile_models.dart';
import 'via_prime_fleet_identity.dart';
import 'via_prime_supabase_client.dart';
class ViaPrimeAdminRepository {
  const ViaPrimeAdminRepository();
  SupabaseClient? get _client => ViaPrimeSupabaseCore.tryClient();
  bool get canUseRemoteData => _client != null;
  Future<ViaPrimeFleetIdentity?> loadFleet() async { final client = _client; if (client == null) return null; final response = await client.from('fleets').select().eq('id', ViaPrimeFleetIdentity.defaultFleetId).maybeSingle(); if (response == null) return null; return ViaPrimeFleetIdentity.fromMap(Map<String, dynamic>.from(response)); }
  Future<List<ViaPrimeCentralDriverSummary>> loadDrivers() async { final client = _client; if (client == null) return const []; final response = await client.from('driver_profiles').select().eq('fleet_id', ViaPrimeFleetIdentity.defaultFleetId).order('created_at', ascending: false); return (response as List).map((item) => ViaPrimeCentralDriverSummary.fromMap(Map<String, dynamic>.from(item as Map))).toList(); }
  Future<List<ViaPrimeCentralCustomerSummary>> loadCustomers() async { final client = _client; if (client == null) return const []; final response = await client.from('customer_profiles').select().eq('fleet_id', ViaPrimeFleetIdentity.defaultFleetId).order('created_at', ascending: false); return (response as List).map((item) => ViaPrimeCentralCustomerSummary.fromMap(Map<String, dynamic>.from(item as Map))).toList(); }
}
