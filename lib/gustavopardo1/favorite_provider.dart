import 'package:flutter/material.dart';
import 'propriedade_api_service.dart';
class FavoriteProvider extends ChangeNotifier {
  List<Propriedade> favoritos = [];
  void addFavorite(Propriedade propriedade) {
    favoritos.add(propriedade);
    notifyListeners();
  }
  void removeFavorite(Propriedade propriedade) {
    favoritos.removeWhere((fav) => fav.id == propriedade.id);
    notifyListeners();
  }
  bool isFavorite(Propriedade propriedade) => favoritos.any((fav) => fav.id ==
      propriedade.id);
}
