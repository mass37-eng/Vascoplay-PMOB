import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPage extends StatefulWidget {
  final LatLng location;
  final String nome;
  const MapPage({super.key, required this.location, required this.nome});
  @override
  State<MapPage> createState() => MapPageState();
}

class MapPageState extends State<MapPage> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  LatLng? _usuario;
  String _erro = '';
  @override
  void initState() {
    super.initState();
    _obterLocalizacao();
  }

  Future<void> _obterLocalizacao() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return setState(() => _erro = 'Ative o GPS do celular.');
    }
    var permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied)
      permissao = await Geolocator.requestPermission();
    if (permissao == LocationPermission.denied ||
        permissao == LocationPermission.deniedForever) {
      return setState(() => _erro = 'Permissão de localização negada.');
    }
    final p = await Geolocator.getCurrentPosition();
    setState(() => _usuario = LatLng(p.latitude, p.longitude));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.black, title: Text(widget.nome)),
      body: _usuario == null
          ? Center(
              child: _erro.isEmpty
                  ? const CircularProgressIndicator()
                  : Text(_erro),
            )
          : _buildMapa(_usuario!),
    );
  }

  Widget _buildMapa(LatLng usuario) {
    final destino = widget.location;
    final metros = Geolocator.distanceBetween(
      usuario.latitude,
      usuario.longitude,
      destino.latitude,
      destino.longitude,
    );
    final distancia = '${(metros / 1000).toStringAsFixed(1)} km';
    final limites = LatLngBounds(
      southwest: LatLng(
        min(usuario.latitude, destino.latitude),
        min(usuario.longitude, destino.longitude),
      ),
      northeast: LatLng(
        max(usuario.latitude, destino.latitude),
        max(usuario.longitude, destino.longitude),
      ),
    );
    return GoogleMap(
      mapType: MapType.normal,
      initialCameraPosition: CameraPosition(target: destino, zoom: 15),
      onMapCreated: (GoogleMapController controller) {
        _controller.complete(controller);
        controller.animateCamera(CameraUpdate.newLatLngBounds(limites, 80));
      },
      markers: {
        Marker(
          markerId: const MarkerId('usuario'),
          position: usuario,
          infoWindow: InfoWindow(
            title: 'Você está aqui',
            snippet: 'Distância até a bilheteria: $distancia',
          ),
        ),
        Marker(
          markerId: const MarkerId('destino'),
          position: destino,
          infoWindow: InfoWindow(
            title: widget.nome,
            snippet: 'Distância: $distancia',
          ),
        ),
      },
    );
  }
}
