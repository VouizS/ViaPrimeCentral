import 'via_prime_roles.dart';

class ViaPrimeAccess {
  const ViaPrimeAccess._();

  static bool canUseCentral(ViaPrimeRole? role) {
    return role == ViaPrimeRole.fleetAdmin || role == ViaPrimeRole.support;
  }

  static bool canManageDrivers(ViaPrimeRole? role) {
    return role == ViaPrimeRole.fleetAdmin || role == ViaPrimeRole.support;
  }

  static bool canManageWallet(ViaPrimeRole? role) {
    return role == ViaPrimeRole.fleetAdmin;
  }

  static bool canRequestRide(ViaPrimeRole? role) {
    return role == ViaPrimeRole.customer;
  }

  static bool canAcceptRide(ViaPrimeRole? role) {
    return role == ViaPrimeRole.driver;
  }

  static String accessMessageForCentral() {
    return 'Entre com uma conta autorizada para gerenciar a operação da frota.';
  }
}
