import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';


class DeviceService {
  static Future<String> generateDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();

    final androidInfo = await deviceInfo.androidInfo;

    final rawDeviceId =
        "${androidInfo.brand}-${androidInfo.model}-${androidInfo.id}";

    final bytes = utf8.encode(rawDeviceId);

    return sha256.convert(bytes).toString();
  }
}