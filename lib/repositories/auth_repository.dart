import 'dart:io' show Platform;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository {
  AuthRepository();

  final FirebaseAuth auth = FirebaseAuth.instance;
  final GoogleSignIn googleSignIn = GoogleSignIn.standard();

  Stream<User?> authState() => auth.authStateChanges();

  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      final provider = GoogleAuthProvider()
        ..addScope('email')
        ..setCustomParameters({'prompt': 'select_account'});
      return auth.signInWithPopup(provider);
    }

    if (!Platform.isAndroid && !Platform.isIOS && !Platform.isMacOS) {
      throw Exception(
        'Google sign-in is not supported on this platform. Use couple code or email instead.',
      );
    }

    final account = await googleSignIn.signIn();
    if (account == null) {
      throw Exception('Google sign-in was cancelled.');
    }

    final authClient = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: authClient.idToken,
      accessToken: authClient.accessToken,
    );

    return auth.signInWithCredential(credential);
  }

  Future<UserCredential> signInAnonymously() {
    return auth.signInAnonymously();
  }

  Future<UserCredential> signInWithEmailPassword({
    required String email,
    required String password,
  }) {
    return auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> signUpWithEmailPassword({
    required String email,
    required String password,
  }) {
    return auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    try {
      await googleSignIn.signOut();
    } catch (_) {
      // Ignore if Google provider was not used.
    }
    await auth.signOut();
  }
}
