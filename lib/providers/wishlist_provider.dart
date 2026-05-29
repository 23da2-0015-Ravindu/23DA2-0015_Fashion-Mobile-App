import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/wishlist_service.dart';

class WishlistProvider extends ChangeNotifier {
  WishlistProvider(this._service);

  final WishlistService _service;

  StreamSubscription<Set<String>>? _sub;
  Set<String> _ids = {};
  String? _uid;

  Set<String> get ids => Set.unmodifiable(_ids);

  bool isWishlisted(String productId) => _ids.contains(productId);

  void syncUid(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = null;
    _ids = {};
    notifyListeners();
    if (uid == null) return;
    _sub = _service.streamWishlistIds(uid).listen((next) {
      _ids = next;
      notifyListeners();
    });
  }

  Future<String?> toggle(Product product, String? uid) async {
    if (uid == null) {
      return 'Sign in to save items to your wishlist.';
    }
    try {
      await _service.toggleWishlist(uid, product);
      return null;
    } catch (_) {
      return 'Could not update wishlist. Try again.';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
