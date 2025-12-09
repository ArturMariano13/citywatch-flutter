import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

import '../services/firestore_service.dart';
import '../models/ocorrencia.dart';
import 'ocorrencia_form_screen.dart';
import '../components/menu_drawer.dart';

class MapaScreen extends StatefulWidget {
  final String? idOcorrencia;

  const MapaScreen({
    this.idOcorrencia,
    super.key
  });

  @override
  State<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends State<MapaScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  GoogleMapController? mapController;

  static const LatLng _defaultLocation = LatLng(-23.5505, -46.6333);
  LatLng _initialCameraPosition = _defaultLocation;

  bool _cameraMovedToUserLocation = false;

  @override
  void initState() {
    super.initState();
    if (widget.idOcorrencia != null) {
      _getOcorrenciaLocation(widget.idOcorrencia!);
    } else {
      _getInitialLocation();
    }
  }

  Future<void> _getOcorrenciaLocation(String id) async {
    try {
      final ocorrenciaDoc = await FirebaseFirestore.instance
          .collection('ocorrencias')
          .doc(id)
          .get();

      if (ocorrenciaDoc.exists) {
        final data = ocorrenciaDoc.data();
        if (data != null && data.containsKey('localizacao')) {
          final GeoPoint geoPoint = data['localizacao'];

          if (mounted) {
            setState(() {
              _initialCameraPosition = LatLng(geoPoint.latitude, geoPoint.longitude);
              _cameraMovedToUserLocation = true;
            });
            mapController?.animateCamera(
              CameraUpdate.newLatLng(_initialCameraPosition),
            );
          }
        }
      }
    } catch (e) {
      print("Erro ao buscar localização da ocorrência ($id): $e. Usando padrão.");
      _getInitialLocation();
    }
  }


  Future<void> _getInitialLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      );
      if (mounted) {
        setState(() {
          _initialCameraPosition = LatLng(position.latitude, position.longitude);
        });
      }
      if (mapController != null && !_cameraMovedToUserLocation) {
        _cameraMovedToUserLocation = true;
        mapController!.animateCamera(
          CameraUpdate.newLatLng(_initialCameraPosition),
        );
      }
    } catch (e) {
      print("Não foi possível obter a localização inicial, usando padrão: $e");
    }
  }

  Set<Marker> _mapOcorrenciasToMarkers(List<Ocorrencia> ocorrencias) {
    return ocorrencias.map((ocorrencia) {
      final markerId = MarkerId(ocorrencia.id!);
      final position = LatLng(
          ocorrencia.localizacao.latitude,
          ocorrencia.localizacao.longitude
      );

      return Marker(
        markerId: markerId,
        position: position,
        infoWindow: InfoWindow(
          title: ocorrencia.titulo,
          snippet: ocorrencia.descricao,
          onTap: () {
            print('Marker tap: ${ocorrencia.titulo}');
          },
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(
            ocorrencia.id == widget.idOcorrencia ? BitmapDescriptor.hueAzure : BitmapDescriptor.hueRed
        ),
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ocorrências no Mapa')),
      drawer: const MenuDrawer(),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const OcorrenciaFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
        tooltip: 'Reportar Nova Ocorrência',
      ),

      body: StreamBuilder<List<Ocorrencia>>(
        stream: _firestoreService.getOcorrencias(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro ao carregar dados: ${snapshot.error}'));
          }

          final Set<Marker> markers = snapshot.hasData && snapshot.data!.isNotEmpty
              ? _mapOcorrenciasToMarkers(snapshot.data!)
              : const {};

          return _buildMap(markers);
        },
      ),
    );
  }

  Widget _buildMap(Set<Marker> markers) {
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: _initialCameraPosition,
        zoom: 14.0,
      ),
      onMapCreated: (controller) {
        mapController = controller;
        if (!_cameraMovedToUserLocation) {
          _cameraMovedToUserLocation = true;
          mapController!.animateCamera(
            CameraUpdate.newLatLng(_initialCameraPosition),
          );
        }
      },
      markers: markers,
      myLocationEnabled: true,
    );
  }
}