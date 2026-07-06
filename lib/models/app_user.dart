class AppUser {
  const AppUser({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.photoUrl,
    required this.partnerCode,
    required this.partnerId,
    required this.pairId,
    required this.fcmToken,
  });

  final String uid;
  final String displayName;
  final String email;
  final String photoUrl;
  final String partnerCode;
  final String? partnerId;
  final String? pairId;
  final String? fcmToken;

  bool get isPaired => partnerId != null && pairId != null;

  AppUser copyWith({
    String? uid,
    String? displayName,
    String? email,
    String? photoUrl,
    String? partnerCode,
    String? partnerId,
    String? pairId,
    String? fcmToken,
    bool clearPartnerId = false,
    bool clearPairId = false,
    bool clearFcmToken = false,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      partnerCode: partnerCode ?? this.partnerCode,
      partnerId: clearPartnerId ? null : (partnerId ?? this.partnerId),
      pairId: clearPairId ? null : (pairId ?? this.pairId),
      fcmToken: clearFcmToken ? null : (fcmToken ?? this.fcmToken),
    );
  }

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      displayName: (map['displayName'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      photoUrl: (map['photoUrl'] ?? '') as String,
      partnerCode: (map['partnerCode'] ?? '') as String,
      partnerId: map['partnerId'] as String?,
      pairId: map['pairId'] as String?,
      fcmToken: map['fcmToken'] as String?,
    );
  }
}
