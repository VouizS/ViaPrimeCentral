class ViaPrimeFleetIdentity {
  const ViaPrimeFleetIdentity({required this.id, required this.name, required this.city, required this.state, required this.isActive});
  final String id;
  final String name;
  final String city;
  final String state;
  final bool isActive;
  static const String defaultFleetId = String.fromEnvironment('VIAPRIME_FLEET_ID', defaultValue: 'via-prime-parauna');
  factory ViaPrimeFleetIdentity.fromMap(Map<String, dynamic> map) => ViaPrimeFleetIdentity(id: (map['id'] ?? defaultFleetId).toString(), name: (map['name'] ?? 'Via Prime').toString(), city: (map['city'] ?? 'Paraúna').toString(), state: (map['state'] ?? 'GO').toString(), isActive: map['is_active'] == true);
}
