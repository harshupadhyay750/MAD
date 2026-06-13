import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';


abstract class BaseAuthRepository {
  Stream<User?> get authStateChanges;
  Future<UserCredential?> signUp(String email, String password);
  Future<UserCredential?> signIn(String email, String password);
  Future<void> signOut();
}

class AuthRepository implements BaseAuthRepository {
  FirebaseAuth? _authInstance;

  FirebaseAuth get _auth {
    try {
      _authInstance ??= FirebaseAuth.instance;
      return _authInstance!;
    } catch (e) {
      throw Exception('Firebase not initialized. Please run "flutterfire configure".');
    }
  }

  @override
  Stream<User?> get authStateChanges {
    try {
      return _auth.authStateChanges();
    } catch (e) {
      return Stream.value(null);
    }
  }

  @override
  Future<UserCredential?> signUp(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<UserCredential?> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }
}

// A simple Mock repository for when Firebase is not yet configured
class MockAuthRepository implements BaseAuthRepository {
  final _stateController = StreamController<User?>();

  @override
  Stream<User?> get authStateChanges => _stateController.stream;

  @override
  Future<UserCredential?> signUp(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    debugPrint('Mock Sign Up: $email');
    _stateController.add(null); // Keep as null for now, or add a mock user
    return null; 
  }

  @override
  Future<UserCredential?> signIn(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    debugPrint('Mock Sign In: $email');
    // If you want to "log in" in mock mode, uncomment this:
    // _stateController.add(null); 
    return null;
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _stateController.add(null);
  }
}


