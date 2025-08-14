



import 'package:coffee_shop/db/favorites_db.dart';
import 'package:flutter/material.dart';


class FavoritesController with ChangeNotifier {
  List<Map<String, dynamic>> favorites = [];

  Future<void> loadFavorites() async {
    favorites = await DBService.getFavorites();
    notifyListeners();
  }

  Future<void> addFavorite(String name, double lat, double lng) async {
    await DBService.addFavorite(name, lat, lng);
    await loadFavorites();
  }

  Future<void> removeFavorite(String name) async {
    await DBService.removeFavorite(name);
    await loadFavorites();
  }

  bool isFavorite(String name) {
    return favorites.any((fav) => fav['name'] == name);
  }
}
