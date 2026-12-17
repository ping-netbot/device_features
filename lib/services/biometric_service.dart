/// Fingerprint authentication. The real implementation uses local_auth.
abstract class BiometricService {
  /// True when the device has enrolled biometrics and can authenticate.
  Future<bool> isAvailable();

  /// Prompts for the fingerprint. True only when the check succeeded.
  Future<bool> authenticate({required String reason});
}
