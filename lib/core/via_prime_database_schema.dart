class ViaPrimeDatabaseTables {
  const ViaPrimeDatabaseTables._();

  static const profiles = 'profiles';
  static const fleetSettings = 'fleet_settings';
  static const customers = 'customers';
  static const drivers = 'drivers';
  static const vehicles = 'vehicles';
  static const driverWallets = 'driver_wallets';
  static const walletLedger = 'wallet_ledger';
  static const rideRequests = 'ride_requests';
  static const rideStatusEvents = 'ride_status_events';
  static const ridePayments = 'ride_payments';
  static const notificationPreferences = 'notification_preferences';
}

class ViaPrimeRideStatus {
  const ViaPrimeRideStatus._();

  static const requested = 'requested';
  static const accepted = 'accepted';
  static const driverOnWay = 'driver_on_way';
  static const driverArrived = 'driver_arrived';
  static const inProgress = 'in_progress';
  static const completed = 'completed';
  static const cancelled = 'cancelled';
}

class ViaPrimeWalletEntryType {
  const ViaPrimeWalletEntryType._();

  static const credit = 'credit';
  static const debit = 'debit';
  static const commission = 'commission';
  static const adjustment = 'adjustment';
}
