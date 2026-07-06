import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../models/activity_item.dart';
import '../models/app_user.dart';
import '../models/pair_settings.dart';
import '../repositories/auth_repository.dart';
import '../repositories/pair_repository.dart';
import '../services/notification_service.dart';

class PairProvider extends ChangeNotifier {
  PairProvider({
    required AuthRepository authRepository,
    required PairRepository pairRepository,
    required NotificationService notificationService,
  }) : _authRepository = authRepository,
       _pairRepository = pairRepository,
       _notificationService = notificationService {
    _authSub = _authRepository.authState().listen(_onAuthChange);
  }

  final AuthRepository _authRepository;
  final PairRepository _pairRepository;
  final NotificationService _notificationService;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<AppUser?>? _userSub;
  StreamSubscription<PairSettings>? _settingsSub;
  StreamSubscription<List<ActivityItem>>? _activitySub;

  User? firebaseUser;
  AppUser? appUser;
  PairSettings settings = PairSettings.defaults();
  List<ActivityItem> activity = [];

  bool isBusy = false;
  bool isGuestMode = false;
  String? error;

  bool get isAuthenticated => firebaseUser != null;
  bool get isAnonymousSession => firebaseUser?.isAnonymous ?? false;
  bool get isPaired => appUser?.isPaired ?? false;

  Future<void> signInWithGoogle() async {
    await _runAuthAction(() async {
      final credential = await _authRepository.signInWithGoogle();
      final user = credential.user;
      if (user == null) {
        throw Exception('Sign in failed.');
      }
      await _prepareSignedInUser(user);
    });
  }

  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    await _runAuthAction(() async {
      final credential = await _authRepository.signInWithEmailPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw Exception('Sign in failed.');
      }
      await _prepareSignedInUser(user);
    });
  }

  Future<void> signUpWithEmailPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    await _runAuthAction(() async {
      final credential = await _authRepository.signUpWithEmailPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw Exception('Sign up failed.');
      }

      final name = displayName.trim().isEmpty
          ? 'PairPulse User'
          : displayName.trim();
      await user.updateDisplayName(name);
      await _prepareSignedInUser(_authRepository.auth.currentUser ?? user);
    });
  }

  Future<void> signInWithCoupleCode({
    required String displayName,
    required String partnerCode,
  }) async {
    String? nextError;
    error = null;
    isBusy = true;
    notifyListeners();

    var createdAnonymousSession = false;

    try {
      isGuestMode = false;

      User? user = firebaseUser;
      if (user == null) {
        final credential = await _authRepository.signInAnonymously();
        user = credential.user;
        createdAnonymousSession = true;
      }

      if (user == null) {
        throw Exception('Unable to start a secure device session.');
      }

      final normalizedName = displayName.trim().isEmpty
          ? 'PairPulse Partner'
          : displayName.trim();
      if ((user.displayName ?? '').trim() != normalizedName) {
        await user.updateDisplayName(normalizedName);
      }

      await _prepareSignedInUser(_authRepository.auth.currentUser ?? user);
      await _pairRepository.connectToPartnerByCode(
        me: user.uid,
        partnerCode: partnerCode,
      );
    } on FirebaseAuthException catch (e) {
      nextError = _authErrorMessage(e);
      if (createdAnonymousSession) {
        await _authRepository.signOut();
      }
    } catch (e) {
      nextError = e.toString().replaceFirst('Exception: ', '');
      if (createdAnonymousSession) {
        await _authRepository.signOut();
      }
    } finally {
      error = nextError;
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> _runAuthAction(Future<void> Function() action) async {
    error = null;
    isBusy = true;
    notifyListeners();

    try {
      isGuestMode = false;
      await action();
    } on FirebaseAuthException catch (e) {
      error = _authErrorMessage(e);
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  String _authErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Email format is invalid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password is too weak (minimum 6 characters).';
      case 'popup-closed-by-user':
        return 'Google sign-in popup was closed.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }

  Future<void> _prepareSignedInUser(User user) async {
    final partnerCode = await _pairRepository.upsertUserProfile(
      uid: user.uid,
      displayName: user.displayName ?? 'PairPulse User',
      email: user.email ?? '',
      photoUrl: user.photoURL ?? '',
    );

    appUser =
        (appUser ??
                AppUser(
                  uid: user.uid,
                  displayName: user.displayName ?? 'PairPulse User',
                  email: user.email ?? '',
                  photoUrl: user.photoURL ?? '',
                  partnerCode: partnerCode,
                  partnerId: null,
                  pairId: null,
                  fcmToken: null,
                ))
            .copyWith(
              displayName: user.displayName ?? 'PairPulse User',
              email: user.email ?? '',
              photoUrl: user.photoURL ?? '',
              partnerCode: partnerCode,
            );
    notifyListeners();

    await _notificationService.requestPermissions();
    await _notificationService.syncToken(user.uid);
  }

  void enterGuestMode() {
    error = null;
    isGuestMode = true;
    notifyListeners();
  }

  void exitGuestMode() {
    error = null;
    isGuestMode = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    isGuestMode = false;
    await _authRepository.signOut();
    await _clearPairSubscriptions();
  }

  Future<void> connectWithCode(String code) async {
    final user = firebaseUser;
    if (user == null || isGuestMode) {
      return;
    }

    error = null;
    isBusy = true;
    notifyListeners();

    try {
      await _pairRepository.connectToPartnerByCode(
        me: user.uid,
        partnerCode: code,
      );
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<String?> regeneratePartnerCode() async {
    final user = firebaseUser;
    if (user == null || isGuestMode) {
      return null;
    }

    error = null;
    isBusy = true;
    notifyListeners();

    try {
      final code = await _pairRepository.regeneratePartnerCode(user.uid);
      if (appUser != null) {
        appUser = appUser!.copyWith(partnerCode: code);
      }
      notifyListeners();
      return code;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      return null;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> sendCustomUpdate(String message) async {
    if (isGuestMode) {
      return;
    }

    final user = firebaseUser;
    final pairId = appUser?.pairId;
    if (user == null || pairId == null) {
      return;
    }

    await _pairRepository.sendActivity(
      pairId: pairId,
      senderId: user.uid,
      senderName: user.displayName ?? 'You',
      message: message,
      type: 'update',
    );
  }

  Future<void> sendQuickReply(String text) async {
    if (isGuestMode) {
      return;
    }

    final user = firebaseUser;
    final pairId = appUser?.pairId;
    if (user == null || pairId == null) {
      return;
    }

    await _pairRepository.sendActivity(
      pairId: pairId,
      senderId: user.uid,
      senderName: user.displayName ?? 'You',
      message: text,
      type: 'quick_reply',
    );
  }

  Future<void> sendManualPrompt() async {
    if (isGuestMode) {
      return;
    }

    final user = firebaseUser;
    final pairId = appUser?.pairId;
    if (user == null || pairId == null) {
      return;
    }

    await _pairRepository.sendActivity(
      pairId: pairId,
      senderId: user.uid,
      senderName: user.displayName ?? 'PairPulse',
      message: settings.promptText,
      type: 'prompt',
    );
  }

  Future<void> saveSettings({
    required String promptText,
    required int promptMinutes,
    required List<String> quickReplies,
  }) async {
    if (isGuestMode) {
      return;
    }

    final pairId = appUser?.pairId;
    if (pairId == null) {
      return;
    }

    final normalized = quickReplies
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .take(5)
        .toList();

    final nextSettings = PairSettings(
      promptText: promptText.trim().isEmpty
          ? AppConstants.defaultPrompt
          : promptText.trim(),
      promptMinutes: promptMinutes.clamp(
        AppConstants.minPromptMinutes,
        AppConstants.maxPromptMinutes,
      ),
      quickReplies: normalized.isEmpty
          ? AppConstants.defaultQuickReplies
          : normalized,
    );

    await _pairRepository.updateSettings(
      pairId: pairId,
      settings: nextSettings,
    );
  }

  Future<void> disconnectPartner() async {
    if (isGuestMode) {
      return;
    }

    final me = appUser;
    if (me == null || me.partnerId == null || me.pairId == null) {
      return;
    }
    await _pairRepository.disconnect(
      myUid: me.uid,
      partnerUid: me.partnerId!,
      pairId: me.pairId!,
    );
  }

  void clearError() {
    error = null;
    notifyListeners();
  }

  Future<void> _onAuthChange(User? user) async {
    firebaseUser = user;
    error = null;

    await _clearPairSubscriptions();

    if (user == null) {
      appUser = null;
      activity = [];
      settings = PairSettings.defaults();
      notifyListeners();
      return;
    }

    isGuestMode = false;
    await _prepareSignedInUser(user);

    _userSub = _pairRepository.watchUser(user.uid).listen((nextUser) {
      appUser = nextUser;
      _bindPairStreams(nextUser?.pairId);
      notifyListeners();
    });
  }

  void _bindPairStreams(String? pairId) {
    _settingsSub?.cancel();
    _activitySub?.cancel();

    settings = PairSettings.defaults();
    activity = [];

    if (pairId == null) {
      notifyListeners();
      return;
    }

    _settingsSub = _pairRepository.watchSettings(pairId).listen((next) {
      settings = next;
      notifyListeners();
    });

    _activitySub = _pairRepository.watchActivity(pairId).listen((items) {
      activity = items;
      notifyListeners();
    });
  }

  Future<void> _clearPairSubscriptions() async {
    await _userSub?.cancel();
    await _settingsSub?.cancel();
    await _activitySub?.cancel();
    _userSub = null;
    _settingsSub = null;
    _activitySub = null;
  }

  @override
  Future<void> dispose() async {
    await _authSub?.cancel();
    await _clearPairSubscriptions();
    super.dispose();
  }
}
