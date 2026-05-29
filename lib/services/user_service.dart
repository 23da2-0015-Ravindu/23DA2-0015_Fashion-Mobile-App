import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show debugPrint;

class UserProfile {
  UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    this.photoUrl,
    this.createdAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String? photoUrl;
  final DateTime? createdAt;

  factory UserProfile.fromMap(Map<String, dynamic> data) {
    final ts = data['createdAt'];
    DateTime? created;
    if (ts is Timestamp) {
      created = ts.toDate();
    }
    final rawPhoto = _parsePhotoUrl(data);
    return UserProfile(
      uid: data['uid'] as String? ?? '',
      fullName: data['fullName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      address: data['address'] as String? ?? '',
      photoUrl: rawPhoto != null && rawPhoto.isNotEmpty ? rawPhoto : null,
      createdAt: created,
    );
  }

  UserProfile withPhotoUrl(String? url) {
    return UserProfile(
      uid: uid,
      fullName: fullName,
      email: email,
      phone: phone,
      address: address,
      photoUrl: url,
      createdAt: createdAt,
    );
  }
}

String? _parsePhotoUrl(Map<String, dynamic> data) {
  final rawPhotoUrl = data['photoUrl'];
  final rawPhotoURL = data['photoURL'];
  debugPrint(
    '[ProfilePhoto][FirestoreRead] raw photoUrl field: $rawPhotoUrl (${rawPhotoUrl?.runtimeType})',
  );
  debugPrint(
    '[ProfilePhoto][FirestoreRead] raw photoURL field: $rawPhotoURL (${rawPhotoURL?.runtimeType})',
  );
  final dynamic v = rawPhotoUrl ?? rawPhotoURL;
  final usedLegacyPhotoURL = rawPhotoUrl == null && rawPhotoURL != null;
  debugPrint('[ProfilePhoto][FirestoreRead] usedLegacyPhotoURL=$usedLegacyPhotoURL');
  if (v == null) {
    debugPrint('[ProfilePhoto][FirestoreRead] final parsed photoUrl: null');
    return null;
  }
  if (v is String) {
    final t = v.trim();
    final out = t.isEmpty ? null : t;
    debugPrint('[ProfilePhoto][FirestoreRead] final parsed photoUrl: $out');
    return out;
  }
  final s = v.toString().trim();
  final out = s.isEmpty ? null : s;
  debugPrint('[ProfilePhoto][FirestoreRead] final parsed photoUrl (toString): $out');
  return out;
}

class UserService {
  UserService([FirebaseFirestore? firestore])
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const String usersCollection = 'users';

  Future<void> createUserDocument({
    required String uid,
    required String fullName,
    required String email,
  }) {
    return _db.collection(usersCollection).doc(uid).set({
      'uid': uid,
      'fullName': fullName.trim(),
      'email': email.trim(),
      'phone': '',
      'address': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<UserProfile?> profileStream(String uid) {
    return _db.collection(usersCollection).doc(uid).snapshots().map((snap) {
      debugPrint(
        '[ProfilePhoto][FirestoreRead] snapshot uid=$uid exists=${snap.exists}',
      );
      if (!snap.exists || snap.data() == null) {
        debugPrint('[ProfilePhoto][FirestoreRead] no document data');
        return null;
      }
      final raw = snap.data()!;
      debugPrint('[ProfilePhoto][FirestoreRead] raw document: $raw');
      final profile = UserProfile.fromMap(raw);
      debugPrint(
        '[ProfilePhoto][FirestoreRead] mapped profile.photoUrl=${profile.photoUrl}',
      );
      return profile;
    });
  }

  Future<void> updateUserProfile({
    required String uid,
    required String fullName,
    required String phone,
    required String address,
  }) {
    return _db.collection(usersCollection).doc(uid).update({
      'fullName': fullName.trim(),
      'phone': phone.trim(),
      'address': address.trim(),
    });
  }

  Future<void> setProfilePhotoUrl({
    required String uid,
    required String photoUrl,
  }) async {
    debugPrint('[ProfilePhoto][FirestoreWrite] setProfilePhotoUrl uid=$uid');
    debugPrint('[ProfilePhoto][FirestoreWrite] writing photoUrl: $photoUrl');
    try {
      await _db.collection(usersCollection).doc(uid).set(
            {'photoUrl': photoUrl},
            SetOptions(merge: true),
          );
      debugPrint('[ProfilePhoto][FirestoreWrite] set(merge) succeeded for uid=$uid');
    } catch (e, st) {
      debugPrint('[ProfilePhoto][FirestoreWrite] setProfilePhotoUrl ERROR: $e');
      debugPrint('[ProfilePhoto][FirestoreWrite] stack: $st');
      rethrow;
    }
  }

  Future<void> clearProfilePhotoUrl(String uid) async {
    debugPrint('[ProfilePhoto][FirestoreWrite] clearProfilePhotoUrl uid=$uid');
    try {
      await _db.collection(usersCollection).doc(uid).update({
        'photoUrl': FieldValue.delete(),
      });
      debugPrint('[ProfilePhoto][FirestoreWrite] FieldValue.delete() succeeded uid=$uid');
    } catch (e, st) {
      debugPrint('[ProfilePhoto][FirestoreWrite] clearProfilePhotoUrl ERROR: $e');
      debugPrint('[ProfilePhoto][FirestoreWrite] stack: $st');
      rethrow;
    }
  }
}
