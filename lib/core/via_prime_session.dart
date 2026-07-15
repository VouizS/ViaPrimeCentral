import 'via_prime_account_role.dart';

class ViaPrimeSessionProfile {
  const ViaPrimeSessionProfile({
    required this.id,
    required this.role,
    required this.displayName,
    this.phone,
  });

  final String id;
  final ViaPrimeAccountRole role;
  final String displayName;
  final String? phone;

  factory ViaPrimeSessionProfile.fromMap(Map<String, dynamic> map) {
    return ViaPrimeSessionProfile(
      id: (map['id'] ?? '').toString(),
      role: ViaPrimeAccountRoleX.fromStorageValue(map['role']?.toString()) ??
          ViaPrimeAccountRole.fleetAdmin,
      displayName: (map['display_name'] ?? '').toString(),
      phone: map['phone']?.toString(),
    );
  }

  bool get canUseCentral {
    return role == ViaPrimeAccountRole.fleetAdmin ||
        role == ViaPrimeAccountRole.support;
  }
}
