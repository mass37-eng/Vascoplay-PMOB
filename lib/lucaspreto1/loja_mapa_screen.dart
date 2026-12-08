import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LojaMapaScreen extends StatefulWidget {
  const LojaMapaScreen({super.key});

  @override
  State<LojaMapaScreen> createState() => _LojaMapaScreenState();
}

class _LojaMapaScreenState extends State<LojaMapaScreen> {
  // Destino padrão (São Januário), usado se o endereço não for encontrado
  LatLng _destino = const LatLng(-22.8909, -43.2270);
  LatLng? _usuario;
  double _distancia = 0; // em metros
  String _mensagem = 'Carregando...';

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    // 1) endereço -> coordenadas (geocoding)
    try {
      var lista = await locationFromAddress('Estádio São Januário, Rio de Janeiro');
      _destino = LatLng(lista.first.latitude, lista.first.longitude);
    } catch (e) {
      // mantém o destino padrão
    }

    // 2) o GPS está ligado?
    if (!await Geolocator.isLocationServiceEnabled()) {
      setState(() => _mensagem = 'Ligue o GPS do celular.');
      return;
    }

    // 3) permissão
    var permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
    }
    if (permissao == LocationPermission.denied ||
        permissao == LocationPermission.deniedForever) {
      setState(() => _mensagem = 'Permissão de localização negada.');
      return;
    }

    // 4) posição atual e distância
    var pos = await Geolocator.getCurrentPosition();
    _distancia = Geolocator.distanceBetween(
        pos.latitude, pos.longitude, _destino.latitude, _destino.longitude);
    setState(() {
      _usuario = LatLng(pos.latitude, pos.longitude);
      _mensagem = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    var km = (_distancia / 1000).toStringAsFixed(2);

    return Scaffold(
      appBar: AppBar(title: const Text('Mapa')),
      body: _usuario == null
          ? Center(child: Text(_mensagem))
          : GoogleMap(
              initialCameraPosition: CameraPosition(target: _usuario!, zoom: 12),
              markers: {
                Marker(
                  markerId: const MarkerId('usuario'),
                  position: _usuario!,
                  infoWindow: InfoWindow(title: 'Você', snippet: 'Distância: $km km'),
                ),
                Marker(
                  markerId: const MarkerId('destino'),
                  position: _destino,
                  infoWindow: InfoWindow(title: 'São Januário', snippet: 'Distância: $km km'),
                ),
              },
            ),
    );
  }
}
