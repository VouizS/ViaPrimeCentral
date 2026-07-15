enum ViaPrimeProfileStatus { pending, approved, blocked, archived }
extension ViaPrimeProfileStatusX on ViaPrimeProfileStatus {
  String get storageValue { switch (this) { case ViaPrimeProfileStatus.pending: return 'pending'; case ViaPrimeProfileStatus.approved: return 'approved'; case ViaPrimeProfileStatus.blocked: return 'blocked'; case ViaPrimeProfileStatus.archived: return 'archived'; } }
  static ViaPrimeProfileStatus fromStorageValue(String? value) { switch (value) { case 'approved': return ViaPrimeProfileStatus.approved; case 'blocked': return ViaPrimeProfileStatus.blocked; case 'archived': return ViaPrimeProfileStatus.archived; case 'pending': default: return ViaPrimeProfileStatus.pending; } }
}
class ViaPrimeCentralDriverSummary {
  const ViaPrimeCentralDriverSummary({required this.id, required this.displayName, required this.status, this.phone, this.vehiclePlate, this.vehicleModel, this.operationalBalanceCents = 0});
  final String id; final String displayName; final String? phone; final ViaPrimeProfileStatus status; final String? vehiclePlate; final String? vehicleModel; final int operationalBalanceCents;
  factory ViaPrimeCentralDriverSummary.fromMap(Map<String, dynamic> map) => ViaPrimeCentralDriverSummary(id: (map['id'] ?? '').toString(), displayName: (map['display_name'] ?? '').toString(), phone: map['phone']?.toString(), status: ViaPrimeProfileStatusX.fromStorageValue(map['status']?.toString()), vehiclePlate: map['vehicle_plate']?.toString(), vehicleModel: map['vehicle_model']?.toString(), operationalBalanceCents: int.tryParse((map['operational_balance_cents'] ?? '0').toString()) ?? 0);
  bool get isPending => status == ViaPrimeProfileStatus.pending;
  bool get canOperate => status == ViaPrimeProfileStatus.approved;
}
class ViaPrimeCentralCustomerSummary {
  const ViaPrimeCentralCustomerSummary({required this.id, required this.displayName, required this.status, this.phone});
  final String id; final String displayName; final String? phone; final ViaPrimeProfileStatus status;
  factory ViaPrimeCentralCustomerSummary.fromMap(Map<String, dynamic> map) => ViaPrimeCentralCustomerSummary(id: (map['id'] ?? '').toString(), displayName: (map['display_name'] ?? '').toString(), phone: map['phone']?.toString(), status: ViaPrimeProfileStatusX.fromStorageValue(map['status']?.toString()));
}
