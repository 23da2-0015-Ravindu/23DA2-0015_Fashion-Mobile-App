import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier, debugPrint, Uint8List;

import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../services/user_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    AuthService? authService,
    UserService? userService,
    StorageService? storageService,
  })  : _auth = authService ?? AuthService(),
        _users = userService ?? UserService(),
        _storage = storageService ?? StorageService() {
    _authSub = _auth.authStateChanges().listen(_onAuthUserChanged);
  }

  final AuthService _auth;
  final UserService _users;
  final StorageService _storage;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<UserProfile?>? _profileSub;

  User? _user;
  UserProfile? _profile;

  User? get user => _user;
  UserProfile? get profile => _profile;

  void _onAuthUserChanged(User? user) {
    debugPrint(
      '[ProfilePhoto][Provider] auth state changed uid=${user?.uid} signedIn=${user != null}',
    );
    _user = user;
    _profileSub?.cancel();
    _profileSub = null;
    _profile = null;
    if (user != null) {
      debugPrint('[ProfilePhoto][Provider] subscribing profileStream uid=${user.uid}');
      _profileSub = _users.profileStream(user.uid).listen(
        (p) {
          debugPrint(
            '[ProfilePhoto][Provider] profile stream emit uid=${user.uid} '
            'profileNull=${p == null} photoUrl=${p?.photoUrl}',
          );
          _profile = p;
          debugPrint('[ProfilePhoto][Provider] notifyListeners() after profile stream');
          notifyListeners();
        },
        onError: (Object e, StackTrace stackTrace) {
          debugPrint('[ProfilePhoto][Provider] profile stream ERROR: $e');
          debugPrint('[ProfilePhoto][Provider] stack: $stackTrace');
          _profile = null;
          notifyListeners();
        },
      );
    }
    notifyListeners();
  }

  Future<String?> signInWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return AuthService.messageForCode(e.code);
    } catch (_) {
      return 'Something went wrong. Please try again.';
    }
  }

  Future<String?> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailPassword(
        email: email,
        password: password,
      );
      final u = cred.user;
      if (u == null) {
        return 'Could not create account.';
      }
      await u.getIdToken(true);
      await _users.createUserDocument(
        uid: u.uid,
        fullName: fullName,
        email: email,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return AuthService.messageForCode(e.code);
    } on FirebaseException catch (e) {
      await _auth.signOut();
      if (e.code == 'permission-denied') {
        return 'Firestore permission denied. In Firebase Console open Firestore → '
            'Rules, publish the rules from firestore.rules in this project, '
            'or run: firebase deploy --only firestore:rules';
      }
      return 'Could not save your profile. Try again.';
    } catch (_) {
      await _auth.signOut();
      return 'Could not save your profile. Check your connection and try again.';
    }
  }

  Future<String?> signOutUser() async {
    try {
      await _auth.signOut();
      return null;
    } catch (_) {
      return 'Could not sign out. Please try again.';
    }
  }

  Future<String?> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email);
  }

  Future<String?> updateProfile({
    required String fullName,
    required String phone,
    required String address,
  }) async {
    final u = _user;
    if (u == null) {
      return 'Not signed in.';
    }
    try {
      await _users.updateUserProfile(
        uid: u.uid,
        fullName: fullName,
        phone: phone,
        address: address,
      );
      return null;
    } catch (_) {
      return 'Could not save profile. Try again.';
    }
  }

  Future<String?> uploadProfilePhoto(Uint8List jpegBytes) async {
    final u = _user;
    if (u == null) {
      debugPrint('[ProfilePhoto][Provider] uploadProfilePhoto aborted: not signed in');
      return 'Not signed in.';
    }
    debugPrint(
      '[ProfilePhoto][Provider] uploadProfilePhoto start uid=${u.uid} bytes=${jpegBytes.length}',
    );
    try {
      final url = await _storage.uploadProfilePhoto(u.uid, jpegBytes);
      await _users.setProfilePhotoUrl(uid: u.uid, photoUrl: url);
      final p = _profile;
      if (p != null && p.uid == u.uid) {
        _profile = p.withPhotoUrl(url);
        debugPrint(
          '[ProfilePhoto][Provider] optimistic update _profile.photoUrl=${_profile?.photoUrl}',
        );
        debugPrint('[ProfilePhoto][Provider] notifyListeners() after optimistic photo upload');
        notifyListeners();
      } else {
        debugPrint(
          '[ProfilePhoto][Provider] skip optimistic update (p=${p != null} uid match=${p?.uid == u.uid})',
        );
      }
      return null;
    } catch (e, st) {
      debugPrint('[ProfilePhoto][Provider] uploadProfilePhoto ERROR: $e');
      debugPrint('[ProfilePhoto][Provider] stack: $st');
      return 'Could not upload photo. Try again.';
    }
  }

  Future<String?> removeProfilePhoto() async {
    final u = _user;
    if (u == null) {
      debugPrint('[ProfilePhoto][Provider] removeProfilePhoto aborted: not signed in');
      return 'Not signed in.';
    }
    debugPrint('[ProfilePhoto][Provider] removeProfilePhoto start uid=${u.uid}');
    try {
      await _storage.deleteProfilePhoto(u.uid);
      await _users.clearProfilePhotoUrl(u.uid);
      final p = _profile;
      if (p != null && p.uid == u.uid) {
        _profile = p.withPhotoUrl(null);
        debugPrint(
          '[ProfilePhoto][Provider] optimistic update _profile.photoUrl cleared -> ${_profile?.photoUrl}',
        );
        debugPrint('[ProfilePhoto][Provider] notifyListeners() after optimistic photo remove');
        notifyListeners();
      }
      return null;
    } catch (e, st) {
      debugPrint('[ProfilePhoto][Provider] removeProfilePhoto ERROR: $e');
      debugPrint('[ProfilePhoto][Provider] stack: $st');
      return 'Could not remove photo. Try again.';
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
