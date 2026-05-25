import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/subscription_model.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import '../repositories/dastarkhan_repository.dart';
import '../services/app_runtime.dart';

class SessionController extends ChangeNotifier {
  SessionController(this._authRepository, this._dastarkhanRepository);

  final AuthRepository _authRepository;
  final DastarkhanRepository _dastarkhanRepository;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const _onboardingKey = 'onboarding_completed';
  static const _languageKey = 'preferred_language';
  static const _themeModeKey = 'theme_mode';
  static const _soundEnabledKey = 'sound_enabled';

  bool _initialized = false;
  bool _isLoading = false;
  bool _onboardingCompleted = false;
  ThemeMode _themeMode = ThemeMode.system;
  bool _soundEnabled = true;
  String _preferredLanguage = 'kk';
  String? _error;
  UserModel? _user;
  SubscriptionModel? _subscription;

  bool get initialized => _initialized;
  bool get isLoading => _isLoading;
  bool get onboardingCompleted => _onboardingCompleted;
  ThemeMode get themeMode => _themeMode;
  bool get soundEnabled => _soundEnabled;
  String? get error => _error;
  UserModel? get user => _user;
  SubscriptionModel? get subscription => _subscription;
  bool get isAuthenticated =>
      _user != null && _authRepository.currentUserId != null;
  bool get isDemoMode => _authRepository.isDemoMode;
  String get preferredLanguage => (_user?.preferredLanguage.isNotEmpty ?? false)
      ? _user!.preferredLanguage
      : _preferredLanguage;
  Locale get locale => Locale(preferredLanguage);
  bool get notificationsEnabled => _user?.notificationEnabled ?? true;
  bool get biometricEnabled => _user?.biometricEnabled ?? false;
  bool get needsEmailVerification => false;

  Future<void> initialize() async {
    if (_initialized) return;

    _setLoading(true);
    _error = null;

    try {
      final prefs = await SharedPreferences.getInstance();
      _onboardingCompleted = prefs.getBool(_onboardingKey) ?? false;
      _themeMode = _parseThemeMode(
        prefs.getString(_themeModeKey),
      );
      _soundEnabled = prefs.getBool(_soundEnabledKey) ?? true;
      _preferredLanguage = prefs.getString(_languageKey) ?? 'kk';

      _user = await _authRepository.getCurrentUserModel();
      if (_user != null && _user!.preferredLanguage.isNotEmpty) {
        _preferredLanguage = _user!.preferredLanguage;
        await prefs.setString(_languageKey, _preferredLanguage);
      }

      await _loadSubscriptionSafely();
      _initialized = true;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
    _onboardingCompleted = true;
    notifyListeners();
  }

  Future<bool> signInWithEmail(String email, String password) async {
    return _handleAuthAction(
      () => _authRepository.signInWithEmail(email.trim(), password),
    );
  }

  Future<bool> registerWithEmail(
    String email,
    String password,
    String name,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final normalizedEmail = email.trim();
    final normalizedName = name.trim();

    try {
      if (!AppRuntime.isFirebaseEnabled) {
        _user = await _authRepository.registerWithEmail(
          normalizedEmail,
          password,
          normalizedName,
        );
        await _loadSubscriptionSafely();
        await _persistLanguage(_user?.preferredLanguage ?? _preferredLanguage);
        _error = null;
        return _user != null;
      }

      final credential = await _auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        _error = 'Пайдаланушы табылмады.';
        return false;
      }

      await firebaseUser.updateDisplayName(normalizedName);

      final userModel = UserModel(
        uid: firebaseUser.uid,
        name: normalizedName,
        email: normalizedEmail,
        address: '',
        avatar: firebaseUser.photoURL,
        createdAt: DateTime.now(),
        preferredLanguage: _preferredLanguage,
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
        emailVerified: firebaseUser.emailVerified,
      );

      try {
        await _firestore.collection('users').doc(firebaseUser.uid).set(
              userModel.toMap(),
              SetOptions(merge: true),
            );
        await _firestore.collection('subscriptions').doc(firebaseUser.uid).set(
              SubscriptionModel(
                uid: firebaseUser.uid,
                startedAt: userModel.createdAt,
              ).toMap(),
              SetOptions(merge: true),
            );
      } catch (e, stackTrace) {
        debugPrint('Firestore save failed, but registration continues: $e');
        debugPrintStack(stackTrace: stackTrace);
      }

      _user = userModel;
      _subscription = SubscriptionModel(
        uid: firebaseUser.uid,
        startedAt: userModel.createdAt,
      );
      _error = null;
      await _persistLanguage(userModel.preferredLanguage);
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint(
        'registerWithEmail FirebaseAuthException [${e.code}]: ${e.message}',
      );
      _error = _mapRegistrationError(e);
      _user = null;
      _subscription = null;
      return false;
    } catch (e, stackTrace) {
      debugPrint('registerWithEmail unexpected error: $e');
      debugPrintStack(stackTrace: stackTrace);
      _error = 'Тіркелу кезінде күтпеген қате шықты.';
      _user = null;
      _subscription = null;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signInWithGoogle() async {
    return _handleAuthAction(_authRepository.signInWithGoogle);
  }

  Future<void> sendVerificationEmail() async {
    _setLoading(true);
    try {
      await _authRepository.sendEmailVerification();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> reloadVerification() async {
    _setLoading(true);
    try {
      final isVerified = await _authRepository.reloadAndCheckVerification();
      _user = _user?.copyWith(emailVerified: isVerified);
      _error = null;
      return isVerified;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    _setLoading(true);
    try {
      await _authRepository.sendPasswordResetEmail(email.trim());
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);

    try {
      await _authRepository.signOut();
      _user = null;
      _subscription = null;
      _error = null;
    } catch (e, stackTrace) {
      debugPrint('Session signOut failed: $e');
      debugPrintStack(stackTrace: stackTrace);
      _error = 'Аккаунттан шығу кезінде қате шықты.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> activatePremium({
    String subscriptionType = 'monthly',
  }) async {
    final uid = _authRepository.currentUserId;
    if (uid == null) return;

    _setLoading(true);

    final pricePerMonth = subscriptionType == 'yearly' ? 2.08 : 3.00;

    try {
      await _dastarkhanRepository.updateSubscription(
        uid: uid,
        isPremium: true,
        subscriptionType: subscriptionType,
        pricePerMonth: pricePerMonth,
      );

      await _authRepository.upgradeToPremium(
        uid,
        subscriptionType: subscriptionType,
        pricePerMonth: pricePerMonth,
      );

      _user = _user?.copyWith(
        isPremium: true,
        dailyLimit: 999,
        dailyScanLimit: 999,
        subscriptionType: subscriptionType,
        premiumActivatedAt: DateTime.now(),
      );

      await _loadSubscriptionSafely();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshUser() async {
    _user = await _authRepository.getCurrentUserModel();
    if (_user != null && _user!.preferredLanguage.isNotEmpty) {
      await _persistLanguage(_user!.preferredLanguage);
    }
    await _loadSubscriptionSafely();
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String preferredLanguage,
    String? avatar,
    String? address,
    String? email,
    String? password,
    Uint8List? avatarBytes,
    String avatarExtension = 'jpg',
    bool? notificationEnabled,
    bool? biometricEnabled,
  }) async {
    _setLoading(true);

    try {
      String? resolvedAvatar = avatar;
      final uid = _authRepository.currentUserId;
      if (avatarBytes != null && uid != null) {
        resolvedAvatar = await _dastarkhanRepository.uploadUserAvatar(
          bytes: avatarBytes,
          uid: uid,
          extension: avatarExtension,
        );
      }

      _user = await _authRepository.updateProfile(
        name: name.trim(),
        preferredLanguage: preferredLanguage,
        avatar: resolvedAvatar,
        address: address?.trim(),
        email: email?.trim(),
        password: password?.trim().isEmpty == true ? null : password?.trim(),
        notificationEnabled: notificationEnabled,
        biometricEnabled: biometricEnabled,
      );

      await _persistLanguage(preferredLanguage);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> setPreferredLanguage(String languageCode) async {
    final normalized = _normalizeLanguage(languageCode);
    _preferredLanguage = normalized;
    await _persistLanguage(normalized);

    if (_user != null) {
      await updateProfile(
        name: _user!.name,
        preferredLanguage: normalized,
        avatar: _user!.avatar,
        address: _user!.address,
        email: _user!.email,
        notificationEnabled: _user!.notificationEnabled,
        biometricEnabled: _user!.biometricEnabled,
      );
      return;
    }

    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
    notifyListeners();
  }

  Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundEnabledKey, enabled);
    notifyListeners();
  }

  Future<void> setNotificationEnabled(bool enabled) async {
    if (_user == null) return;
    await updateProfile(
      name: _user!.name,
      preferredLanguage: preferredLanguage,
      avatar: _user!.avatar,
      address: _user!.address,
      email: _user!.email,
      notificationEnabled: enabled,
      biometricEnabled: _user!.biometricEnabled,
    );
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    if (_user == null) return;
    await updateProfile(
      name: _user!.name,
      preferredLanguage: preferredLanguage,
      avatar: _user!.avatar,
      address: _user!.address,
      email: _user!.email,
      notificationEnabled: _user!.notificationEnabled,
      biometricEnabled: enabled,
    );
  }

  Future<bool> consumeRecipeDetailOpen() async {
    final currentUser = _user;
    final uid = _authRepository.currentUserId;
    if (currentUser == null || uid == null) return false;

    if (currentUser.isPremium) {
      return true;
    }

    if (currentUser.dailyRecipesUsed >= currentUser.dailyLimit) {
      return false;
    }

    await _authRepository.incrementDailyUsage(uid);
    _user = currentUser.copyWith(
      dailyRecipesUsed: currentUser.dailyRecipesUsed + 1,
      lastResetDate: DateTime.now(),
    );
    notifyListeners();
    return true;
  }

  Future<bool> consumeSuccessfulScan() async {
    final currentUser = _user;
    final uid = _authRepository.currentUserId;
    if (currentUser == null || uid == null) return false;

    if (currentUser.isPremium) {
      return true;
    }

    if (currentUser.dailyScansUsed >= currentUser.dailyScanLimit) {
      return false;
    }

    await _authRepository.incrementDailyScanUsage(uid);
    _user = currentUser.copyWith(
      dailyScansUsed: currentUser.dailyScansUsed + 1,
      lastResetDate: DateTime.now(),
    );
    notifyListeners();
    return true;
  }

  Future<void> deleteAccount() async {
    _setLoading(true);

    try {
      await _authRepository.deleteAccount();
      _user = null;
      _subscription = null;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> _handleAuthAction(
    Future<UserModel?> Function() action,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await action();
      if (_user != null && _user!.preferredLanguage.isNotEmpty) {
        await _persistLanguage(_user!.preferredLanguage);
      }
      await _loadSubscriptionSafely();
      _error = null;
      return _user != null;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadSubscription() async {
    final uid = _authRepository.currentUserId;

    if (uid == null) {
      _subscription = null;
      return;
    }

    _subscription = await _dastarkhanRepository.getSubscription(uid);
  }

  Future<void> _loadSubscriptionSafely() async {
    try {
      await _loadSubscription();
    } catch (e, stackTrace) {
      debugPrint('Subscription load failed: $e');
      debugPrintStack(stackTrace: stackTrace);
      _subscription = null;
    }
  }

  Future<void> _persistLanguage(String languageCode) async {
    final normalized = _normalizeLanguage(languageCode);
    _preferredLanguage = normalized;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, normalized);
  }

  String _normalizeLanguage(String languageCode) {
    switch (languageCode) {
      case 'ru':
      case 'en':
        return languageCode;
      default:
        return 'kk';
    }
  }

  ThemeMode _parseThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _mapRegistrationError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Бұл email бұрыннан тіркелген.';
      case 'invalid-email':
        return 'Email форматы қате.';
      case 'weak-password':
        return 'Құпия сөз тым әлсіз. Кем дегенде 6 символ енгізіңіз.';
      case 'network-request-failed':
        return 'Интернет байланысын тексеріңіз.';
      case 'operation-not-allowed':
        return 'Firebase Auth-та Email/Password provider өшіп тұр.';
      default:
        return e.message ?? 'Тіркелу кезінде қате шықты.';
    }
  }
}
