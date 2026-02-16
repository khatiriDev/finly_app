import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BiometricServices {
  static const String biometricKey = "biometric_enabled";
  final LocalAuthentication auth = LocalAuthentication();

  Future<bool> isBiometricAvailable() async {
    return await auth.canCheckBiometrics;
  }

  Future<bool> authenticate() async {
    return await auth.authenticate(
      localizedReason: 'تایید اثرانگشت',
      options: const AuthenticationOptions(
        biometricOnly: true,
        stickyAuth: true,
      ),
    );
  }

  Future<void> enableBiometric(bool enabled) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(biometricKey, enabled);
  }

  Future<bool> isEnabled() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(biometricKey) ?? false;
  }
}
