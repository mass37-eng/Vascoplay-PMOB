import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapaEstadioScreen extends StatefulWidget {
  const MapaEstadioScreen({super.key});

  @override
  State<MapaEstadioScreen> createState() => _MapaEstadioScreenState();
}

class _MapaEstadioScreenState extends State<MapaEstadioScreen> {
  Completer<GoogleMapController> _controller = Completer<GoogleMapController>();

  static const String enderecoEstadio =
      'Rua General Almério de Moura, 131, São Cristóvão, Rio de Janeiro';
  static const LatLng estadioFixo = LatLng(-22.8929, -43.2271);

  late Future<({LatLng minhaLocalizacao, LatLng estadio, double distanciaKm, Set<Marker> markers})>
  futureMapa;

  @override
  void initState() {
    super.initState();
    futureMapa = carregarMapa();
  }

  Future<({LatLng minhaLocalizacao, LatLng estadio, double distanciaKm, Set<Marker> markers})>
  carregarMapa() async {
    _controller = Completer<GoogleMapController>();
    var minhaPosicao = await _determinePosition();
    LatLng minhaLocalizacao = LatLng(minhaPosicao.latitude, minhaPosicao.longitude);
    LatLng estadio = await buscarEstadio();

    double distancia = Geolocator.distanceBetween(
      minhaLocalizacao.latitude,
      minhaLocalizacao.longitude,
      estadio.latitude,
      estadio.longitude,
    );

    double distanciaKm = distancia / 1000;

    Set<Marker> markers = {
      Marker(
        markerId: MarkerId('1'),
        position: minhaLocalizacao,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: InfoWindow(
          title: 'Você está aqui!',
          snippet: 'Distância de ${distanciaKm.toStringAsFixed(2)} km até São Januário',
        ),
      ),
      Marker(
        markerId: MarkerId('2'),
        position: estadio,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(
          title: 'Estádio de São Januário',
          snippet: 'Distância de ${distanciaKm.toStringAsFixed(2)} km',
        ),
      ),
    };

    return (
    minhaLocalizacao: minhaLocalizacao,
    estadio: estadio,
    distanciaKm: distanciaKm,
    markers: markers,
    );
  }

  Future<LatLng> buscarEstadio() async {
    try {
      List<Location> locations = await locationFromAddress(enderecoEstadio);
      return LatLng(locations[0].latitude, locations[0].longitude);
    } catch (e) {
      return estadioFixo;
    }
  }

  Future<void> enquadrar(LatLng a, LatLng b) async {
    GoogleMapController controller = await _controller.future;

    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(
        a.latitude < b.latitude ? a.latitude : b.latitude,
        a.longitude < b.longitude ? a.longitude : b.longitude,
      ),
      northeast: LatLng(
        a.latitude > b.latitude ? a.latitude : b.latitude,
        a.longitude > b.longitude ? a.longitude : b.longitude,
      ),
    );

    await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 90));
    await Future.delayed(const Duration(milliseconds: 500));
    await controller.showMarkerInfoWindow(MarkerId('1'));
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('O serviço de localização está desativado.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Permissão de localização negada.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Permissão de localização negada permanentemente. Habilite nas configurações do aparelho.',
      );
    }

    return await Geolocator.getCurrentPosition();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'COMO CHEGAR',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {
              setState(() {
                futureMapa = carregarMapa();
              });
            },
          ),
        ],
      ),
      body: FutureBuilder(
        future: futureMapa,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return buildErro(snapshot.error.toString());
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }

          var dados = snapshot.requireData;

          return Stack(
            children: [
              GoogleMap(
                mapType: MapType.normal,
                markers: dados.markers,
                initialCameraPosition: CameraPosition(target: dados.estadio, zoom: 13),
                onMapCreated: (GoogleMapController controller) {
                  if (!_controller.isCompleted) {
                    _controller.complete(controller);
                  }
                  enquadrar(dados.minhaLocalizacao, dados.estadio);
                },
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.directions, color: Colors.white),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Distância até São Januário: ${dados.distanciaKm.toStringAsFixed(2)} km',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget buildErro(String mensagem) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_off, color: Colors.white54, size: 48),
            const SizedBox(height: 12),
            Text(
              mensagem,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  futureMapa = carregarMapa();
                });
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE02020)),
              child: const Text('TENTAR NOVAMENTE', style: TextStyle(color: Colors.white)),
            ),
            TextButton(
              onPressed: Geolocator.openAppSettings,
              child: const Text('Abrir configurações'),
            ),
          ],
        ),
      ),
    );
  }
}