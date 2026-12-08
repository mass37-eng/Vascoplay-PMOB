import 'package:flutter/foundation.dart';

// Guarda o cartão escolhido. Uma tela grava e a outra lê.
class CartaoProvider extends ChangeNotifier {
  String titulo = 'Camisas Negras';
  double valor = 13.98;

  void guardar(String novoTitulo, double novoValor) {
    titulo = novoTitulo;
    valor = novoValor;
    notifyListeners();
  }
}
