import 'package:bloc/bloc.dart';
import 'package:weather_app/api/weather_api.dart';
import 'package:weather_app/bloc/weather_bloc/weather_event.dart';
import 'package:weather_app/bloc/weather_bloc/weather_state.dart';
import 'package:weather_app/models/weather_data.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final WeatherApi api;
  WeatherBloc(this.api) : super(WeatherInitial()) {
    on<FetchWeather>((event, emit) async {
      emit(WeatherLoading());
      try {
        final data = await api.fetchWeatherData(event.lat, event.lon);
        emit(WeatherLoaded(WeatherData(
          city: data['name'],
          description: data['weather'][0]['description'],
          temperature: data['main']['temp'],
          humidity: data['main']['humidity'],
          iconCode: data['weather'][0]['icon'],
        )));
      } catch (e) {
        emit(WeatherError(e.toString()));
      }
    });
  }
}
