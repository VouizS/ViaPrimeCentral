enum ViaPrimeRole {
  customer,
  driver,
  fleetAdmin,
  support,
}

extension ViaPrimeRoleLabel on ViaPrimeRole {
  String get label {
    switch (this) {
      case ViaPrimeRole.customer:
        return 'Cliente';
      case ViaPrimeRole.driver:
        return 'Motorista';
      case ViaPrimeRole.fleetAdmin:
        return 'Frota';
      case ViaPrimeRole.support:
        return 'Suporte';
    }
  }

  String get storageValue {
    switch (this) {
      case ViaPrimeRole.customer:
        return 'customer';
      case ViaPrimeRole.driver:
        return 'driver';
      case ViaPrimeRole.fleetAdmin:
        return 'fleet_admin';
      case ViaPrimeRole.support:
        return 'support';
    }
  }

  static ViaPrimeRole? fromStorageValue(String? value) {
    switch (value) {
      case 'customer':
        return ViaPrimeRole.customer;
      case 'driver':
        return ViaPrimeRole.driver;
      case 'fleet_admin':
        return ViaPrimeRole.fleetAdmin;
      case 'support':
        return ViaPrimeRole.support;
      default:
        return null;
    }
  }
}
