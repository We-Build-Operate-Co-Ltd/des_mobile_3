import 'dart:convert';

import 'package:des/models/mock_data.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'config.dart';

class ManageStorage {
  static createProfile({dynamic value, String? key}) async {
    FlutterSecureStorage storage = const FlutterSecureStorage();

    // debugPrint(key);
    // debugPrint(value);

    await storage.write(key: 'profileCategory', value: key);
    await storage.write(
        key: 'profileImageUrl', value: value?['imageUrl'] ?? '');

    await storage.write(
        key: 'profileCode$version', value: value?['code'] ?? '');
    await storage.write(key: 'profileData', value: json.encode(value));
  }

  static createSecureStorage({dynamic key, String? value}) async {
    FlutterSecureStorage storage = const FlutterSecureStorage();
    await storage.write(key: key, value: value);
  }

  static dynamic getMockProfileData() async {
    FlutterSecureStorage storage = const FlutterSecureStorage();
    var data = await storage.read(key: 'profileData') ?? '';
    if (data.isEmpty) {
      // for test
      await mockCreateProfileData();
      getMockProfileData();
    } else {
      var result = json.decode(data);
      return result;
    }
  }

  static deleteStorageAll() {
    FlutterSecureStorage storage = const FlutterSecureStorage();
    storage.deleteAll();
  }

  static read(String key) async {
    FlutterSecureStorage storage = const FlutterSecureStorage();
    return await storage.read(key: key) ?? '';
  }

  static deleteStorage(key) {
    FlutterSecureStorage storage = const FlutterSecureStorage();
    storage.delete(key: key);
  }

  static Future<Map<String, dynamic>?> readObject(String key) async {
    final String raw = await read(key);
    if (raw.isEmpty) return null;
    try {
      final decoded = json.decode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  static readDynamic(String key) async {
    FlutterSecureStorage storage = const FlutterSecureStorage();
    var result = await storage.read(key: key) ?? '';
    return json.decode(result);
  }
}
