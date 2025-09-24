import 'package:equatable/equatable.dart';

class LocationState extends Equatable {
  final double latitude;
  final double longitude;

  const LocationState({required this.latitude, required this.longitude});

  @override
  List<Object> get props => [latitude, longitude];

  LocationState copyWith({double? latitude, double? longitude}) {
    return LocationState(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
