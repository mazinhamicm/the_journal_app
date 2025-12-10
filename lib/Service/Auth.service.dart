import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app_fixed/hidden_drawer.dart';
import '../main.dart';

class AuthClass {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
  scopes: <String>[
    'email',
    'https://www.googleapis.com/auth/contacts.readonly',
  ],
);


  final FirebaseAuth _auth = FirebaseAuth.instance;

  // GOOGLE SIGN-IN
  Future<void> googleSignIn(BuildContext context) async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _showSnackBar(context, 'Google sign in was cancelled');
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await _auth.signInWithCredential(credential);

      // Save login status
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(SAVE_KEY, true);

      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HidddenDrawer()),
          (route) => false,
        );
      }
    } catch (e) {
      _showSnackBar(context, e.toString());
    }
  }

  // PHONE VERIFICATION
  Future<void> verifyPhoneNumber(
    String phoneNumber,
    BuildContext context,
    Function(String verificationId) onCodeSent,
  ) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          _showSnackBar(context, 'Phone verification completed automatically');
        },
        verificationFailed: (FirebaseAuthException e) {
          _showSnackBar(context, 'Verification failed: ${e.message}');
        },
        codeSent: (String verificationId, int? resendToken) {
          _showSnackBar(context, 'Verification code sent');
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _showSnackBar(context, 'Auto retrieval timeout');
        },
      );
    } catch (e) {
      _showSnackBar(context, e.toString());
    }
  }

  Future<void> signInWithSmsCode(
    BuildContext context,
    String verificationId,
    String smsCode,
  ) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      await _auth.signInWithCredential(credential);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(SAVE_KEY, true);

      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HidddenDrawer()),
          (route) => false,
        );
      }
      _showSnackBar(context, 'Logged in successfully');
    } catch (e) {
      _showSnackBar(context, 'Error: ${e.toString()}');
    }
  }

  void _showSnackBar(BuildContext context, String text) {
    if (context.mounted) {
      final snackBar = SnackBar(content: Text(text));
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    }
  }
}
