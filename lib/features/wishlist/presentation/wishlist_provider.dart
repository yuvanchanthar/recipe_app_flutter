import 'package:flutter/material.dart';
import '../../../../core/local/hive_service.dart';

class WishlistProvider extends ChangeNotifier {
  final HiveService _hiveService;

  WishlistProvider(this._hiveService);

  List<int> _wishlistIds = [];
  List<int> get wishlistIds => _wishlistIds;

  Future<void> loadWishlist() async {
    final box = _hiveService.get(HiveService.wishlistBox, 'ids', defaultValue: <int>[]);
    if (box != null) {
      _wishlistIds = List<int>.from(box);
    }
    notifyListeners();
  }

  Future<void> toggleWishlist(int recipeId) async {
    if (_wishlistIds.contains(recipeId)) {
      _wishlistIds.remove(recipeId);
    } else {
      _wishlistIds.add(recipeId);
    }
    await _hiveService.put(HiveService.wishlistBox, 'ids', _wishlistIds);
    notifyListeners();
  }

  bool isInWishlist(int recipeId) => _wishlistIds.contains(recipeId);
}
