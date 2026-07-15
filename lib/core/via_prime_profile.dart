import 'via_prime_roles.dart';

class ViaPrimeProfile {
  const ViaPrimeProfile({
    required this.id,
    required this.role,
    required this.displayName,
    this.phone,
    this.isActive = true,
  });

  final String id;
  final ViaPrimeRole role;
  final String displayName;
  final String? phone;
  final bool isActive;

  factory ViaPrimeProfile.fromMap(Map<String, dynamic> map) {
    return ViaPrimeProfile(
      id: (map['id'] ?? '').toString(),
      role: ViaPrimeRoleLabel.fromStorageValue(map['role']?.toString()) ?? ViaPrimeRole.customer,
      displayName: (map['display_name'] ?? '').toString(),
      phone: map['phone']?.toString(),
      isActive: map['is_active'] != false,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'role': role.storageValue,
        'display_name': displayName,
        'phone': phone,
        'is_active': isActive,
      };
}
