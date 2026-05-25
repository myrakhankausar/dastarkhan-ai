import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/subscription_model.dart';
import '../models/user_model.dart';
import 'app_runtime.dart';

class AuthService {
  static bool _demoSessionEnabled = true;
  static bool _googleSignInInitialized = false;
  static UserModel _demoUser = UserModel(
    uid: 'demo-user',
    name: 'Web Demo',
    email: 'demo@dastarkhan.ai',
    address: 'Almaty',
    avatar: null,
    createdAt: DateTime(2026, 1, 1),
    preferredLanguage: 'kk',
    isPremium: false,
    dailyRecipesUsed: 0,
    dailyScansUsed: 0,
    dailyLimit: 5,
    dailyScanLimit: 5,
    favoritesCount: 2,
    premiumActivatedAt: null,
    subscriptionType: 'free',
    notificationEnabled: true,
    biometricEnabled: false,
    lastResetDate: DateTime(2026, 1, 1),
    emailVerified: true,
  );

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  bool get isDemoMode => AppRuntime.isDemoMode;
  String? get currentUserId => AppRuntime.isFirebaseEnabled
      ? _auth.currentUser?.uid
      : (_demoSessionEnabled ? _demoUser.uid : null);
  String? get currentUserEmail => AppRuntime.isFirebaseEnabled
      ? _auth.currentUser?.email
      : (_demoSessionEnabled ? _demoUser.email : null);
  String? get currentUserPhotoUrl => AppRuntime.isFirebaseEnabled
      ? _auth.currentUser?.photoURL
      : (_demoSessionEnabled ? _demoUser.avatar : null);

  User? get currentUser =>
      AppRuntime.isFirebaseEnabled ? _auth.currentUser : null;

  Stream<User?> get authStateChanges => AppRuntime.isFirebaseEnabled
      ? _auth.authStateChanges()
      : Stream<User?>.value(null);

  Future<UserModel?> signInWithEmailPassword(
      String email, String password) async {
    if (!AppRuntime.isFirebaseEnabled) {
      return _activateDemoSession(email: email.trim());
    }

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _getOrCreateUserModel(credential.user!);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<UserModel?> registerWithEmailPassword(
    String email,
    String password,
    String name,
  ) async {
    if (!AppRuntime.isFirebaseEnabled) {
      return _activateDemoSession(
        email: email.trim(),
        name: name.trim().isEmpty ? null : name.trim(),
      );
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await credential.user!.updateDisplayName(name.trim());

      final userModel = UserModel(
        uid: credential.user!.uid,
        name: name.trim(),
        email: email.trim(),
        address: '',
        avatar: credential.user!.photoURL,
        createdAt: DateTime.now(),
        preferredLanguage: 'kk',
        isPremium: false,
        dailyRecipesUsed: 0,
        dailyScansUsed: 0,
        dailyLimit: 5,
        dailyScanLimit: 5,
        favoritesCount: 0,
        premiumActivatedAt: null,
        subscriptionType: 'free',
        notificationEnabled: true,
        biometricEnabled: false,
        lastResetDate: DateTime.now(),
        emailVerified: credential.user!.emailVerified,
      );

      await _createUserDocuments(userModel);
      return userModel;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<UserModel?> signInWithGoogle() async {
    if (!AppRuntime.isFirebaseEnabled) {
      return _activateDemoSession();
    }

    try {
      if (kIsWeb) {
        final provider = GoogleAuthProvider()
          ..setCustomParameters({
            'prompt': 'select_account',
          });

        final userCredential = await _auth.signInWithPopup(provider);
        final user = userCredential.user;

        if (user == null) {
          throw 'Google арқылы кіргеннен кейін пайдаланушы табылмады';
        }

        return _getOrCreateUserModel(
          user,
          isGoogleSignIn: true,
        );
      }

      await _initializeGoogleSignIn();
      final googleUser = await GoogleSignIn.instance.authenticate();
      final googleAuth = googleUser.authentication;

      if (googleAuth.idToken == null) {
        throw 'Google ID token алынбады';
      }

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      return _getOrCreateUserModel(
        userCredential.user!,
        isGoogleSignIn: true,
      );
    } on GoogleSignInException catch (e) {
      throw 'Google кіру қатесі: ${e.description ?? e.code.name}';
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Google кіру қатесі: $e';
    }
  }

  Future<void> signOut() async {
    if (!AppRuntime.isFirebaseEnabled) {
      _demoSessionEnabled = false;
      return;
    }

    try {
      if (_googleSignInInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (e, stackTrace) {
      debugPrint('Google sign out failed: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      await _auth.signOut();
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    if (!AppRuntime.isFirebaseEnabled) return;

    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> sendEmailVerification() async {
    if (!AppRuntime.isFirebaseEnabled) return;
    final user = _auth.currentUser;
    if (user == null) return;
    await user.sendEmailVerification();
  }

  Future<bool> reloadAndCheckVerification() async {
    if (!AppRuntime.isFirebaseEnabled) return true;

    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    final refreshedUser = _auth.currentUser;
    if (refreshedUser == null) return false;

    await _firestore.collection('users').doc(refreshedUser.uid).set({
      'emailVerified': refreshedUser.emailVerified,
    }, SetOptions(merge: true));

    return refreshedUser.emailVerified;
  }

  Future<UserModel?> getCurrentUserModel() async {
    if (!AppRuntime.isFirebaseEnabled) {
      if (!_demoSessionEnabled) return null;
      _resetDemoUsageIfNeeded();
      return _demoUser;
    }

    final user = _auth.currentUser;
    if (user == null) return null;
    return _getOrCreateUserModel(user);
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
  }) async {
    if (!AppRuntime.isFirebaseEnabled) {
      _demoUser = _demoUser.copyWith(
        name: name.trim(),
        preferredLanguage: preferredLanguage,
        avatar: avatar,
        address: address ?? _demoUser.address,
        email:
            email?.trim().isNotEmpty == true ? email!.trim() : _demoUser.email,
        notificationEnabled:
            notificationEnabled ?? _demoUser.notificationEnabled,
        biometricEnabled: biometricEnabled ?? _demoUser.biometricEnabled,
      );
      return _demoUser;
    }

    final user = _auth.currentUser;
    if (user == null) return null;

    await user.updateDisplayName(name.trim());
    if (avatar != null) {
      await user.updatePhotoURL(avatar);
    }
    if (email != null &&
        email.trim().isNotEmpty &&
        email.trim() != (user.email ?? '')) {
      await user.verifyBeforeUpdateEmail(email.trim());
    }
    if (password != null && password.trim().isNotEmpty) {
      await user.updatePassword(password.trim());
    }

    await _firestore.collection('users').doc(user.uid).set({
      'name': name.trim(),
      'preferredLanguage': preferredLanguage,
      'avatar': avatar ?? user.photoURL,
      'address': address?.trim() ?? '',
      'email':
          email?.trim().isNotEmpty == true ? email!.trim() : (user.email ?? ''),
      'notificationEnabled': notificationEnabled ?? true,
      'biometricEnabled': biometricEnabled ?? false,
      'emailVerified': user.emailVerified,
    }, SetOptions(merge: true));

    return _getOrCreateUserModel(user);
  }

  Future<void> incrementDailyUsage(String uid) async {
    if (!AppRuntime.isFirebaseEnabled) {
      _resetDemoUsageIfNeeded();
      _demoUser = _demoUser.copyWith(
        dailyRecipesUsed: _demoUser.dailyRecipesUsed + 1,
        lastResetDate: DateTime.now(),
      );
      return;
    }

    await _firestore.collection('users').doc(uid).set({
      'dailyRecipesUsed': FieldValue.increment(1),
      'lastResetDate': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }

  Future<void> incrementDailyScanUsage(String uid) async {
    if (!AppRuntime.isFirebaseEnabled) {
      _resetDemoUsageIfNeeded();
      _demoUser = _demoUser.copyWith(
        dailyScansUsed: _demoUser.dailyScansUsed + 1,
        lastResetDate: DateTime.now(),
      );
      return;
    }

    await _firestore.collection('users').doc(uid).set({
      'dailyScansUsed': FieldValue.increment(1),
      'lastResetDate': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }

  Future<void> updateFavoritesCount(String uid, int delta) async {
    if (!AppRuntime.isFirebaseEnabled) {
      _demoUser = _demoUser.copyWith(
        favoritesCount: (_demoUser.favoritesCount + delta).clamp(0, 999),
      );
      return;
    }

    await _firestore.collection('users').doc(uid).set({
      'favoritesCount': FieldValue.increment(delta),
    }, SetOptions(merge: true));
  }

  Future<void> upgradeToPremium(
    String uid, {
    String subscriptionType = 'monthly',
    double pricePerMonth = 2.99,
  }) async {
    if (!AppRuntime.isFirebaseEnabled) {
      _demoUser = _demoUser.copyWith(
        isPremium: true,
        dailyLimit: 999,
        dailyScanLimit: 999,
        subscriptionType: subscriptionType,
        premiumActivatedAt: DateTime.now(),
      );
      return;
    }

    final activatedAt = DateTime.now();
    await _firestore.collection('users').doc(uid).set({
      'isPremium': true,
      'dailyLimit': 999,
      'dailyScanLimit': 999,
      'subscriptionType': subscriptionType,
      'premiumActivatedAt': activatedAt.toIso8601String(),
    }, SetOptions(merge: true));

    final subscription = SubscriptionModel(
      uid: uid,
      plan: subscriptionType,
      isPremium: true,
      pricePerMonth: pricePerMonth,
      status: 'active',
      startedAt: activatedAt,
      expiresAt: subscriptionType == 'yearly'
          ? activatedAt.add(const Duration(days: 365))
          : activatedAt.add(const Duration(days: 30)),
    );

    await _firestore
        .collection('subscriptions')
        .doc(uid)
        .set(subscription.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteAccount() async {
    if (!AppRuntime.isFirebaseEnabled) {
      _demoSessionEnabled = false;
      return;
    }

    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .delete()
        .catchError((_) {});
    await _firestore
        .collection('subscriptions')
        .doc(user.uid)
        .delete()
        .catchError((_) {});
    await user.delete();
  }

  Future<void> _initializeGoogleSignIn() async {
    if (_googleSignInInitialized) return;
    await GoogleSignIn.instance.initialize();
    _googleSignInInitialized = true;
  }

  Future<UserModel> _getOrCreateUserModel(
    User user, {
    bool isGoogleSignIn = false,
  }) async {
    final doc = await _firestore.collection('users').doc(user.uid).get();

    if (!doc.exists) {
      final newUser = UserModel(
        uid: user.uid,
        name: user.displayName ?? 'Пайдаланушы',
        email: user.email ?? '',
        address: '',
        avatar: user.photoURL,
        createdAt: DateTime.now(),
        preferredLanguage: 'kk',
        isPremium: false,
        dailyRecipesUsed: 0,
        dailyScansUsed: 0,
        dailyLimit: 5,
        dailyScanLimit: 5,
        favoritesCount: 0,
        premiumActivatedAt: null,
        subscriptionType: 'free',
        notificationEnabled: true,
        biometricEnabled: false,
        lastResetDate: DateTime.now(),
        emailVerified: user.emailVerified,
        welcomeEmailSent: false,
      );
      await _createUserDocuments(newUser);
      if (isGoogleSignIn) {
        await _sendWelcomeEmailIfNeeded(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          alreadySent: false,
        );
      }
      return newUser.copyWith(
        welcomeEmailSent: isGoogleSignIn,
      );
    }

    final data = doc.data()!;
    final userModel = UserModel.fromMap(data, user.uid);
    final normalized = await _normalizeDailyCounters(userModel);
    await _firestore.collection('users').doc(user.uid).set({
      'emailVerified': user.emailVerified,
      'avatar': user.photoURL ?? userModel.avatar,
      'name': user.displayName ?? userModel.name,
      'email': user.email ?? userModel.email,
    }, SetOptions(merge: true));
    if (isGoogleSignIn) {
      await _sendWelcomeEmailIfNeeded(
        uid: user.uid,
        email: user.email ?? userModel.email,
        displayName: user.displayName ?? userModel.name,
        alreadySent: userModel.welcomeEmailSent,
      );
    }
    return normalized.copyWith(
      emailVerified: user.emailVerified,
      avatar: user.photoURL ?? normalized.avatar,
      name: user.displayName ?? normalized.name,
      email: user.email ?? normalized.email,
      welcomeEmailSent: isGoogleSignIn ? true : normalized.welcomeEmailSent,
    );
  }

  Future<void> _createUserDocuments(UserModel userModel) async {
    await _firestore
        .collection('users')
        .doc(userModel.uid)
        .set(userModel.toMap(), SetOptions(merge: true));

    await _firestore.collection('subscriptions').doc(userModel.uid).set(
          SubscriptionModel(
            uid: userModel.uid,
            startedAt: userModel.createdAt,
          ).toMap(),
          SetOptions(merge: true),
        );
  }

  Future<void> _sendWelcomeEmailIfNeeded({
    required String uid,
    required String? email,
    required String? displayName,
    required bool alreadySent,
  }) async {
    final trimmedEmail = email?.trim() ?? '';
    if (alreadySent || trimmedEmail.isEmpty) {
      return;
    }

    final safeName = (displayName?.trim().isNotEmpty ?? false)
        ? displayName!.trim()
        : 'there';

    final batch = _firestore.batch();
    final mailRef = _firestore.collection('mail').doc();
    batch.set(mailRef, {
      'to': [trimmedEmail],
      'userId': uid,
      'message': {
        'subject': 'Welcome to Dastarkhan AI',
        'text':
            'Hello $safeName,\nWelcome to Dastarkhan AI!\nYou successfully signed in with Google.',
        'html':
            '<p>Hello $safeName,</p><p>Welcome to Dastarkhan AI!</p><p>You successfully signed in with Google.</p>',
      },
    });
    batch.set(
        _firestore.collection('users').doc(uid),
        {
          'welcomeEmailSent': true,
        },
        SetOptions(merge: true));
    await batch.commit();
  }

  Future<UserModel> _normalizeDailyCounters(UserModel userModel) async {
    final now = DateTime.now();
    final lastReset = userModel.lastResetDate ?? now;
    if (now.difference(lastReset).inDays < 1) {
      return userModel;
    }

    final resetUser = userModel.copyWith(
      dailyRecipesUsed: 0,
      dailyScansUsed: 0,
      lastResetDate: now,
    );

    await _firestore.collection('users').doc(userModel.uid).set({
      'dailyRecipesUsed': 0,
      'dailyScansUsed': 0,
      'lastResetDate': now.toIso8601String(),
    }, SetOptions(merge: true));

    return resetUser;
  }

  UserModel _activateDemoSession({
    String? email,
    String? name,
    String? avatar,
  }) {
    _demoSessionEnabled = true;
    _resetDemoUsageIfNeeded();
    _demoUser = _demoUser.copyWith(
      email: (email != null && email.isNotEmpty) ? email : _demoUser.email,
      name: (name != null && name.isNotEmpty) ? name : _demoUser.name,
      avatar: avatar ?? _demoUser.avatar,
      lastResetDate: _demoUser.lastResetDate ?? DateTime.now(),
      emailVerified: true,
    );
    return _demoUser;
  }

  void _resetDemoUsageIfNeeded() {
    final now = DateTime.now();
    final lastReset = _demoUser.lastResetDate ?? now;
    if (now.difference(lastReset).inDays >= 1) {
      _demoUser = _demoUser.copyWith(
        dailyRecipesUsed: 0,
        dailyScansUsed: 0,
        lastResetDate: now,
      );
    }
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Пайдаланушы табылмады';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email немесе құпия сөз қате';
      case 'email-already-in-use':
        return 'Бұл email тіркелген';
      case 'invalid-email':
        return 'Email форматы қате';
      case 'weak-password':
        return 'Құпия сөз тым әлсіз (кем дегенде 6 символ)';
      case 'network-request-failed':
        return 'Интернет байланысын тексеріңіз';
      case 'requires-recent-login':
        return 'Қауіпсіздік үшін қайта кіріп, әрекетті тағы орындаңыз';
      default:
        return 'Қате орын алды: ${e.message}';
    }
  }
}
