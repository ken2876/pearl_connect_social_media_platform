import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> sendOtp(String phone, Function(String verificationId) codeSent) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phone,
      verificationCompleted: (credential) async => await _auth.signInWithCredential(credential),
      verificationFailed: (e) => throw Exception(e.message),
      codeSent: (id, _) => codeSent(id),
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<User?> verifyOtp(String verificationId, String smsCode) async {
    final cred = PhoneAuthProvider.credential(verificationId: verificationId, smsCode: smsCode);
    final result = await _auth.signInWithCredential(cred);
    return result.user;
  }

  User? get currentUser => _auth.currentUser;

  Future<void> signOut() async => await _auth.signOut();
}
