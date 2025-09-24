import 'package:weather_app/models/weather_data.dart';

abstract class WeatherState {}
class WeatherInitial extends WeatherState {}
class WeatherLoading extends WeatherState {}
class WeatherLoaded extends WeatherState {
  final WeatherData data;
  WeatherLoaded(this.data);
}
class WeatherError extends WeatherState {
  final String message;
  WeatherError(this.message);
}
