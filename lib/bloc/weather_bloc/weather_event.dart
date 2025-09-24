abstract class WeatherEvent {}
class FetchWeather extends WeatherEvent {
  final double lat, lon;
  FetchWeather(this.lat, this.lon);
}


