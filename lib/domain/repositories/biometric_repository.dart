/// The fingerprint gate, behind an interface so the screen can ask for it without
/// importing local_auth and the tests can answer yes or no.
abstract class BiometricRepository {
  Future<bool> isAvailable();

  Future<bool> authenticate({required String reason});
}
