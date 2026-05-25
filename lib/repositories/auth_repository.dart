import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthRepository {
  AuthRepository(this._authService);

  final AuthService _authService;

  Stream<User?> get authStateChanges => _authService.authStateChanges;
  bool get isDemoMode => _authService.isDemoMode;
  String? get currentUserId => _authService.currentUserId;
  String? get currentUserEmail => _authService.currentUserEmail;
  String? get currentUserPhotoUrl => _authService.currentUserPhotoUrl;

  Future<UserModel?> signInWithEmail(String email, String password) {
    return _authService.signInWithEmailPassword(email, password);
  }

  Future<UserModel?> registerWithEmail(
    String email,
    String password,
    String name,
  ) {
    return _authService.registerWithEmailPassword(email, password, name);
  }

  Future<UserModel?> signInWithGoogle() {
    return _authService.signInWithGoogle();
  }

  Future<void> signOut() {
    return _authService.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _authService.sendPasswordResetEmail(email);
  }

  Future<void> sendEmailVerification() {
    return _authService.sendEmailVerification();
  }

  Future<bool> reloadAndCheckVerification() {
    return _authService.reloadAndCheckVerification();
  }

  Future<UserModel?> getCurrentUserModel() {
    return _authService.getCurrentUserModel();
  }

  Future<UserModel?> updateProfile({
    required String name,
    required String preferredLanguage,
    String? avatar,
    String? address,
    String? email,
    String? password,
    bool? notificationEnabled,
    bool? biometricEnabled,
  }) {
    return _authService.updateProfile(
      name: name,
      preferredLanguage: preferredLanguage,
      avatar: avatar,
      address: address,
      email: email,
      password: password,
      notificationEnabled: notificationEnabled,
      biometricEnabled: biometricEnabled,
    );
  }

  Future<void> incrementDailyUsage(String uid) {
    return _authService.incrementDailyUsage(uid);
  }

  Future<void> incrementDailyScanUsage(String uid) {
    return _authService.incrementDailyScanUsage(uid);
  }

  Future<void> upgradeToPremium(
    String uid, {
    String subscriptionType = 'monthly',
    double pricePerMonth = 2.99,
  }) {
    return _authService.upgradeToPremium(
      uid,
      subscriptionType: subscriptionType,
      pricePerMonth: pricePerMonth,
    );
  }

  Future<void> updateFavoritesCount(String uid, int delta) {
    return _authService.updateFavoritesCount(uid, delta);
  }

  Future<void> deleteAccount() {
    return _authService.deleteAccount();
  }
}
