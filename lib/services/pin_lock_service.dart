import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinLockService {
  static const String _pinKey = 'user_pin';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<void> setPin(String pin) async {
    await _storage.write(key: _pinKey, value: pin);
  }

  static Future<String?> getPin() async {
    return await _storage.read(key: _pinKey);
  }

  static Future<void> removePin() async {
    await _storage.delete(key: _pinKey);
  }

  static Future<bool> hasPin() async {
    final pin = await getPin();
    return pin != null && pin.isNotEmpty;
  }

  static Future<bool> verifyPin(String pin) async {
    final storedPin = await getPin();
    return storedPin == pin;
  }
}