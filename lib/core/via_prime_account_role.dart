enum ViaPrimeAccountRole {
  customer,
  driver,
  fleetAdmin,
  support,
}

extension ViaPrimeAccountRoleX on ViaPrimeAccountRole {
  String get storageValue {
    switch (this) {
      case ViaPrimeAccountRole.customer:
        return 'customer';
      case ViaPrimeAccountRole.driver:
        return 'driver';
      case ViaPrimeAccountRole.fleetAdmin:
        return 'fleet_admin';
      case ViaPrimeAccountRole.support:
        return 'support';
    }
  }

  static ViaPrimeAccountRole? fromStorageValue(String? value) {
    switch (value) {
      case 'customer':
        return ViaPrimeAccountRole.customer;
      case 'driver':
        return ViaPrimeAccountRole.driver;
      case 'fleet_admin':
        return ViaPrimeAccountRole.fleetAdmin;
      case 'support':
        return ViaPrimeAccountRole.support;
      default:
        return null;
    }
  }
}
