import 'dart:convert';

import 'package:des/login_first.dart';
import 'package:des/menu.dart';
import 'package:des/shared/config.dart';
import 'package:des/shared/debug_access_token.dart';
import 'package:des/shared/secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VerifyCompletePage extends StatefulWidget {
  const VerifyCompletePage({
    super.key,
    this.action = 'create',
    this.registration,
  });

  final Map<String, dynamic>? registration;

  final String action;

  @override
  State<VerifyCompletePage> createState() => _VerifyCompletePageState();
}

class _VerifyCompletePageState extends State<VerifyCompletePage> {
  bool _continuing = false;
  String? _error;

  Future<void> _continue() async {
    if (_continuing) return;
    setState(() {
      _continuing = true;
      _error = null;
    });

    var stage = 'registration data';
    try {
      if (widget.action == 'create') {
        final registration = widget.registration ??
            await ManageStorage.readObject('tempRegister');
        final email = registration?['email'];
        final password = registration?['password'];
        if (registration == null ||
            email is! String ||
            email.trim().isEmpty ||
            password is! String ||
            password.isEmpty) {
          throw StateError('Missing registration credentials');
        }

        final dio = Dio();
        stage = 'Keycloak token';
        final tokenResponse = await dio.post(
          '$ssoURL/realms/$keycloakReaml/protocol/openid-connect/token',
          data: {
            'username': email.trim(),
            'password': password,
            'client_id': clientID,
            'client_secret': clientSecret,
            'grant_type': 'password',
          },
          options: Options(contentType: 'application/x-www-form-urlencoded'),
        );
        final tokenBody = tokenResponse.data;
        final token = tokenBody is Map ? tokenBody['access_token'] : null;
        if (token is! String || token.isEmpty) {
          throw StateError('Missing access token');
        }
        debugPrintDccAccessToken(token);

        final auth = Options(headers: {'Authorization': 'Bearer $token'});
        stage = 'Keycloak userinfo';
        final userInfo = await dio.get(
          '$ssoURL/realms/$keycloakReaml/protocol/openid-connect/userinfo',
          options: auth,
        );
        stage = 'ProfileMe';
        final response = await dio.get(
          // '$bdeURL/api/user/ProfileMe',
          '$server/dcc-api/m/profile/me',
          options: auth,
        );
        final body = response.data;
        final profile = body is Map ? body['data'] : null;
        if (userInfo.data is! Map<String, dynamic> ||
            body is! Map ||
            body['success'] == false ||
            profile is! Map<String, dynamic> ||
            profile['userid'] == null) {
          debugPrint(
              'ProfileMe after registration: HTTP ${response.statusCode}, '
              'data type ${profile.runtimeType}');
          throw StateError('Invalid member profile');
        }

        stage = 'local storage';
        final localProfile = Map<String, dynamic>.of(registration)
          ..remove('password');
        await ManageStorage.createProfile(
          value: localProfile,
          key: registration['category2'],
        );
        await ManageStorage.createSecureStorage(
          key: 'loginData',
          value: json.encode(userInfo.data),
        );
        await ManageStorage.createSecureStorage(
          key: 'profileMe',
          value: json.encode(profile),
        );
        await ManageStorage.createSecureStorage(
          key: 'accessToken',
          value: token,
        );
        ManageStorage.deleteStorage('tempRegister');
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('thaiDCode');
      await prefs.remove('thaiDState');
      await prefs.remove('thaiDAction');
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const Menu()),
        (route) => false,
      );
    } catch (e) {
      final httpStatus = e is DioError ? e.response?.statusCode : null;
      debugPrint('Continue after registration failed at $stage: '
          '${e.runtimeType}, HTTP $httpStatus');
      if (!mounted) return;
      const message =
          'สมัครแล้ว แต่โหลดโปรไฟล์ไม่ได้ กรุณาลองอีกครั้งหรือเข้าสู่ระบบ';
      setState(() => _error = message);
      Fluttertoast.showToast(msg: message);
    } finally {
      if (mounted) setState(() => _continuing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => Future.value(false),
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF4FF),
        body: Center(
          child: SizedBox(
            height: 390,
            child: Column(
              children: [
                Image.asset(
                  'assets/images/like_success.png',
                  height: 150,
                  width: 150,
                ),
                Text(
                  'ลงทะเบียนสมาชิก\nและยืนยันตัวตนสำเร็จ!',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).primaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GestureDetector(
                    onTap: _continuing ? null : _continue,
                    child: Container(
                      height: 50,
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius: BorderRadius.circular(7),
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 4,
                            color: Color(0x40F3D2FF),
                            offset: Offset(0, 4),
                          )
                        ],
                      ),
                      child: Text(
                        _continuing ? 'กำลังโหลด…' : 'OK',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_error != null && !_continuing)
                  TextButton(
                    onPressed: () {
                      ManageStorage.deleteStorage('tempRegister');
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                            builder: (_) => const LoginFirstPage()),
                        (route) => false,
                      );
                    },
                    child: const Text('กลับไปเข้าสู่ระบบ'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
