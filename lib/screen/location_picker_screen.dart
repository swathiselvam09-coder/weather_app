import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:weather_app/bloc/location_bloc/location_bloc.dart';
import 'package:weather_app/bloc/location_bloc/location_event.dart';
import 'package:weather_app/bloc/location_bloc/location_state.dart';

class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isSearching = false;
  bool _isGettingLocation = false;
  String? _errorMessage;
  String? _lastFoundName;
  static const String _geoApiKey = '19dfec88da3c71cf3d0ad795c765e99f';

  Future<bool> _handlePermission(BuildContext context) async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnack('Location services are disabled');
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showSnack('Location permission denied');
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showSnack(
        'Location permissions are permanently denied. Please enable them in settings.',
      );
      return false;
    }

    return true;
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickCurrentLocation(BuildContext context) async {
    setState(() {
      _errorMessage = null;
      _isGettingLocation = true;
    });

    try {
      final hasPermission = await _handlePermission(context);
      if (!hasPermission) return;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      context.read<LocationBloc>().add(
        UpdateLocation(
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );

      setState(() {
        _lastFoundName = 'Current location';
      });

      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() {
        _errorMessage = 'Error getting location: $e';
      });
      _showSnack(_errorMessage ?? 'Unknown error');
    } finally {
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  Future<void> _searchCity(BuildContext context, String city) async {
    final query = city.trim();
    if (query.isEmpty) {
      _showSnack('Please enter a city name');
      return;
    }

    setState(() {
      _isSearching = true;
      _errorMessage = null;
      _lastFoundName = null;
    });

    final url = Uri.parse(
      'https://api.openweathermap.org/geo/1.0/direct?q=${Uri.encodeComponent(query)}&limit=1&appid=$_geoApiKey',
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw Exception('Geocoding API returned ${response.statusCode}');
      }

      final data = jsonDecode(response.body);
      if (data is List && data.isNotEmpty) {
        final entry = data[0];
        final lat = (entry['lat'] as num).toDouble();
        final lon = (entry['lon'] as num).toDouble();
        final name = (entry['name'] ?? query).toString();
        final country = (entry['country'] ?? '').toString();
        final label = country.isNotEmpty ? '$name, $country' : name;

        context.read<LocationBloc>().add(
          UpdateLocation(latitude: lat, longitude: lon),
        );

        setState(() {
          _lastFoundName = label;
        });

        if (mounted) Navigator.pop(context);
      } else {
        setState(() {
          _errorMessage = 'City not found';
        });
        _showSnack('City not found');
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error searching city: $e';
      });
      _showSnack(_errorMessage ?? 'Unknown error while searching');
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildSearchBox(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(14),
        child: TextField(
          controller: _controller,
          textInputAction: TextInputAction.search,
          onSubmitted: (value) => _searchCity(context, value),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: 'Search city (e.g. London)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.white,
            suffixIcon: _isSearching
                ? const Padding(
                    padding: EdgeInsets.all(10.0),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () => _searchCity(context, _controller.text),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildLocationCard(LocationState state) {
    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
        child: Column(
          children: [
            if (_lastFoundName != null)
              Text(
                _lastFoundName!,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (_lastFoundName != null) const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _infoColumn('Latitude', state.latitude.toStringAsFixed(4)),
                _verticalDivider(),
                _infoColumn('Longitude', state.longitude.toStringAsFixed(4)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoColumn(String title, String value) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(width: 1, height: 40, color: Colors.grey.shade300);
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            backgroundColor: Color(0x1DE9B6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _isGettingLocation
              ? null
              : () => _pickCurrentLocation(context),
          icon: _isGettingLocation
              ? const SizedBox.shrink()
              : const Icon(Icons.my_location),
          label: _isGettingLocation
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Use Current Location'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            side: BorderSide(color: Colors.white.withOpacity(0.6)),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.check, color: Colors.white),
          label: const Text(
            'Set Location',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Choose Location'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4CC3FE), Color(0xFF373B44)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: BlocBuilder<LocationBloc, LocationState>(
            builder: (context, state) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildSearchBox(context),
                    ),
                    const SizedBox(height: 22),
                    _buildLocationCard(state),
                    const SizedBox(height: 22),
                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.redAccent),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    const SizedBox(height: 18),
                    _buildActionButtons(context),
                    const SizedBox(height: 30),
                    const Text(
                      'Tip: you can search city name or use device location',
                      style: TextStyle(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
