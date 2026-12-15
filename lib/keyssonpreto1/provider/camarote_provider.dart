import 'package:flutter/material.dart';

import '../database_helper_camarotes.dart';

class CamaroteProvider extends ChangeNotifier {
  List<CamaroteRegistro> reservas = [];

  addReserva(CamaroteRegistro reserva) {
    reservas.add(reserva);
    notifyListeners();
  }

  isReservado(String plano) {
    for (var reserva in reservas) {
      if (reserva.plano == plano) {
        return true;
      }
    }

    return false;
  }
}