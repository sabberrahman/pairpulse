import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../models/activity_item.dart';
import '../models/app_user.dart';
import '../models/pair_settings.dart';

class PairRepository {
  PairRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final Random _random = Random();

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _pairs =>
      _firestore.collection('pairs');

  Stream<AppUser?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return null;
      }
      return AppUser.fromMap(uid, snapshot.data()!);
    });
  }

  Future<String> upsertUserProfile({
    required String uid,
    required String displayName,
    required String email,
    required String photoUrl,
  }) async {
    final code = await _ensurePartnerCode(uid);
    await _users.doc(uid).set({
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'partnerCode': code,
      'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return code;
  }

  Future<void> updateFcmToken({
    required String uid,
    required String? token,
  }) async {
    await _users.doc(uid).set({
      'fcmToken': token,
      'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<String> _ensurePartnerCode(String uid) async {
    final existing = await _users.doc(uid).get();
    final oldCode = existing.data()?['partnerCode'] as String?;
    if (oldCode != null && oldCode.isNotEmpty) {
      return oldCode;
    }
    return _generateUniquePartnerCode(excludeUid: uid);
  }

  Future<String> _generateUniquePartnerCode({String? excludeUid}) async {
    for (var i = 0; i < 10; i++) {
      final code = _generateCode();
      final taken = await _users
          .where('partnerCode', isEqualTo: code)
          .limit(1)
          .get();
      if (taken.docs.isEmpty ||
          taken.docs.every((doc) => doc.id == excludeUid)) {
        return code;
      }
    }
    return _generateCode();
  }

  String _generateCode() {
    const letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return List.generate(
      6,
      (_) => letters[_random.nextInt(letters.length)],
    ).join();
  }

  Future<String> regeneratePartnerCode(String uid) async {
    final meRef = _users.doc(uid);
    final meSnap = await meRef.get();
    if (!meSnap.exists) {
      throw Exception('Profile not found. Please sign in again.');
    }

    if (meSnap.data()?['partnerId'] != null) {
      throw Exception('You cannot change code while connected to a partner.');
    }

    final nextCode = await _generateUniquePartnerCode(excludeUid: uid);
    await meRef.set({
      'partnerCode': nextCode,
      'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return nextCode;
  }

  Future<void> connectToPartnerByCode({
    required String me,
    required String partnerCode,
  }) async {
    final normalizedCode = partnerCode.trim().toUpperCase();
    if (normalizedCode.isEmpty) {
      throw Exception('Partner code is required.');
    }

    final meRef = _users.doc(me);
    final meSnap = await meRef.get();
    if (!meSnap.exists) {
      throw Exception('Your profile does not exist yet. Sign in again.');
    }

    final meData = meSnap.data()!;
    if (meData['partnerId'] != null) {
      throw Exception('You are already connected to a partner.');
    }

    final partnerQuery = await _users
        .where('partnerCode', isEqualTo: normalizedCode)
        .limit(1)
        .get();

    if (partnerQuery.docs.isEmpty) {
      throw Exception('Partner code not found.');
    }

    final partnerSnap = partnerQuery.docs.first;
    if (partnerSnap.id == me) {
      throw Exception('You cannot connect to yourself.');
    }

    final partnerData = partnerSnap.data();
    if (partnerData['partnerId'] != null) {
      throw Exception('This person is already paired.');
    }

    final pairId = _pairIdFor(me, partnerSnap.id);
    final pairRef = _pairs.doc(pairId);

    await _firestore.runTransaction((transaction) async {
      final meTx = await transaction.get(meRef);
      final partnerRef = _users.doc(partnerSnap.id);
      final partnerTx = await transaction.get(partnerRef);

      final mePartner = meTx.data()?['partnerId'];
      final partnerPartner = partnerTx.data()?['partnerId'];
      if (mePartner != null || partnerPartner != null) {
        throw Exception('One of you is already connected.');
      }

      transaction.set(meRef, {
        'partnerId': partnerSnap.id,
        'pairId': pairId,
        'lastSeen': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      transaction.set(partnerRef, {
        'partnerId': me,
        'pairId': pairId,
        'lastSeen': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      transaction.set(pairRef, {
        'members': [me, partnerSnap.id],
        'createdAt': FieldValue.serverTimestamp(),
        'settings': PairSettings.defaults().toMap(),
        'nextPromptAt': Timestamp.fromDate(
          DateTime.now().add(const Duration(minutes: 60)),
        ),
      }, SetOptions(merge: true));
    });

    await sendActivity(
      pairId: pairId,
      senderId: me,
      senderName: meData['displayName'] as String? ?? 'Partner',
      message: 'Connected with your partner. Say hello 👋',
      type: 'system',
    );
  }

  String _pairIdFor(String a, String b) {
    final ids = [a, b]..sort();
    return '${ids.first}_${ids.last}';
  }

  Stream<PairSettings> watchSettings(String pairId) {
    return _pairs.doc(pairId).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return PairSettings.defaults();
      }
      final data = snapshot.data();
      return PairSettings.fromMap(data?['settings'] as Map<String, dynamic>?);
    });
  }

  Future<void> updateSettings({
    required String pairId,
    required PairSettings settings,
  }) async {
    await _pairs.doc(pairId).set({
      'settings': settings.toMap(),
      'nextPromptAt': Timestamp.fromDate(
        DateTime.now().add(Duration(minutes: settings.promptMinutes)),
      ),
    }, SetOptions(merge: true));
  }

  Stream<List<ActivityItem>> watchActivity(String pairId) {
    return _pairs
        .doc(pairId)
        .collection('activity')
        .orderBy('createdAt', descending: true)
        .limit(80)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ActivityItem.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> sendActivity({
    required String pairId,
    required String senderId,
    required String senderName,
    required String message,
    required String type,
  }) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) {
      return;
    }

    await _pairs.doc(pairId).collection('activity').add({
      'senderId': senderId,
      'senderName': senderName,
      'message': trimmed,
      'type': type,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> disconnect({
    required String myUid,
    required String partnerUid,
    required String pairId,
  }) async {
    final myRef = _users.doc(myUid);
    final partnerRef = _users.doc(partnerUid);

    await _firestore.runTransaction((transaction) async {
      transaction.set(myRef, {
        'partnerId': null,
        'pairId': null,
      }, SetOptions(merge: true));
      transaction.set(partnerRef, {
        'partnerId': null,
        'pairId': null,
      }, SetOptions(merge: true));
    });

    await sendActivity(
      pairId: pairId,
      senderId: myUid,
      senderName: 'System',
      message: 'Connection ended.',
      type: 'system',
    );
  }

  Future<void> seedPrompt(String pairId) async {
    await _pairs.doc(pairId).collection('activity').add({
      'senderId': 'system',
      'senderName': 'PairPulse',
      'message': AppConstants.defaultPrompt,
      'type': 'prompt',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
