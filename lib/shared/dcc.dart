import 'package:des/shared/secure_storage.dart';
import 'package:dio/dio.dart';

import 'config.dart';
import 'extension.dart';

class DCCProvider {
  static Future<String> getImageProfile() async {
    try {
      final profileMe = await ManageStorage.readObject('profileMe');
      final userId = profileMe?['userid'];
      if (userId == null || userId.toString().isEmpty) return '';
      var response =
          await Dio().get('$bdeURL/api/user/GetImageProfile/$userId');

      return response.data is String ? response.data as String : '';
      // setState(() {
      //   _imageProfile = responseCenter.data;
      // });
    } catch (e) {
      logE('_getImageProfile');
      return '';
    }
  }
}
