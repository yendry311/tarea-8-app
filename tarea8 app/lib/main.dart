import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tarea 8 - Mapa',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const InputScreen(),
    );
  }
}

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _surnameCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lonCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _surnameCtrl.dispose();
    _latCtrl.dispose();
    _lonCtrl.dispose();
    super.dispose();
  }

  String? _validateCoord(String? value, {required double min, required double max}) {
    if (value == null || value.trim().isEmpty) return 'Campo requerido';
    final v = double.tryParse(value.replaceAll(',', '.'));
    if (v == null) return 'Debe ser un número válido';
    if (v < min || v > max) return 'Valor fuera de rango ($min..$max)';
    return null;
  }

  void _goToMap() {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameCtrl.text.trim();
    final surname = _surnameCtrl.text.trim();
    final lat = double.parse(_latCtrl.text.replaceAll(',', '.'));
    final lon = double.parse(_lonCtrl.text.replaceAll(',', '.'));

    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => MapScreen(
        name: name,
        surname: surname,
        latitude: lat,
        longitude: lon,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Entrada de datos')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Nombre',
                              prefixIcon: Icon(Icons.person),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Campo requerido' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _surnameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Apellido',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Campo requerido' : null,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _latCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Latitud',
                                    prefixIcon: Icon(Icons.location_on),
                                  ),
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                                  validator: (v) => _validateCoord(v, min: -90, max: 90),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _lonCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Longitud',
                                    prefixIcon: Icon(Icons.location_on_outlined),
                                  ),
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                                  validator: (v) => _validateCoord(v, min: -180, max: 180),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: FilledButton.icon(
                              icon: const Icon(Icons.map),
                              label: const Text('Siguiente — Ver en mapa'),
                              onPressed: _goToMap,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    'Introduce un lugar (por ejemplo: 40.4168, -3.7038 para Madrid)',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MapScreen extends StatefulWidget {
  final String name;
  final String surname;
  final double latitude;
  final double longitude;

  const MapScreen({required this.name, required this.surname, required this.latitude, required this.longitude, super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  String? _addressLabel;
  bool _loadingAddress = false;

  @override
  void initState() {
    super.initState();
    // Prefetch address so popup shows quickly
    _fetchAddress();
  }

  Future<void> _fetchAddress() async {
    setState(() => _loadingAddress = true);
    final addr = await _reverseGeocode(widget.latitude, widget.longitude);
    setState(() {
      _addressLabel = addr;
      _loadingAddress = false;
    });
  }

  Future<String> _reverseGeocode(double lat, double lon) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': lat.toString(),
        'lon': lon.toString(),
        'accept-language': 'es'
      });
      final resp = await http.get(uri, headers: {
        // Nominatim requires a valid User-Agent identifying the application
        'User-Agent': 'tarea8_app/1.0 (example@example.com)'
      });
      if (resp.statusCode != 200) return 'Dirección no disponible';
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      if (data['address'] == null) return data['display_name'] ?? 'Dirección no disponible';
      final addr = data['address'] as Map<String, dynamic>;
      String? city = addr['city'] ?? addr['town'] ?? addr['village'] ?? addr['hamlet'] ?? addr['municipality'];
      city ??= addr['county'];
      final country = addr['country'];
      if (city != null && country != null) return '$city, $country';
      if (country != null) return country;
      return data['display_name'] ?? 'Dirección no disponible';
    } catch (e) {
      return 'Dirección no disponible';
    }
  }

  void _showInfoSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.person_pin_circle, size: 28, color: Colors.teal),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('${widget.name} ${widget.surname}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cerrar'),
                )
              ],
            ),
            const SizedBox(height: 8),
            Text('Coordenadas: ${widget.latitude.toStringAsFixed(6)}, ${widget.longitude.toStringAsFixed(6)}'),
            const SizedBox(height: 8),
            Text('Lugar: ${_addressLabel ?? 'No disponible'}', style: const TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final center = LatLng(widget.latitude, widget.longitude);
    final markers = <Marker>[
      Marker(
        point: center,
        width: 56,
        height: 56,
        builder: (ctx) => GestureDetector(
          onTap: _showInfoSheet,
          child: const Icon(Icons.location_on, size: 48, color: Colors.redAccent),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Mapa — Marcador')),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              center: center,
              zoom: 13,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'tarea8_app',
              ),
              MarkerLayer(markers: markers),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${widget.name} ${widget.surname}', style: const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Text(_loadingAddress ? 'Obteniendo dirección...' : (_addressLabel ?? 'Dirección no disponible')),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _showInfoSheet,
                      icon: const Icon(Icons.info_outline),
                      label: const Text('Ver'),
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
