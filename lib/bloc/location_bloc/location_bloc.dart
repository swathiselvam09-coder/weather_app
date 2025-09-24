import 'package:flutter_bloc/flutter_bloc.dart';
import 'location_event.dart';
import 'location_state.dart';

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  LocationBloc() : super(const LocationState(latitude: 0.0, longitude: 0.0)) {
    on<UpdateLocation>((event, emit) {
      emit(state.copyWith(latitude: event.latitude, longitude: event.longitude));
    });
  }
}
