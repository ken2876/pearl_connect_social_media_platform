import 'package:flutter/material.dart';
import '../../../data/services/auth_service.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService = AuthService();
  String _verificationId = '';

  String get verificationId => _verificationId;

  void sendOtp(String phone) {
    _authService.sendOtp(phone, (id) {
      _verificationId = id;
      notifyListeners();
    });
  }

  Future<void> verifyOtp(String code) async {
    await _authService.verifyOtp(_verificationId, code);
  }
}
