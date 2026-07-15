enum ViaPrimeConnectionState {
  ready,
  waitingConfiguration,
  unavailable,
}

extension ViaPrimeConnectionStateX on ViaPrimeConnectionState {
  bool get canUseRemoteData => this == ViaPrimeConnectionState.ready;
}
