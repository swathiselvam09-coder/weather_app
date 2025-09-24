
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:weather_app/models/weather_data.dart';

// class WeatherInfoWidget extends StatelessWidget {
//   final WeatherData weatherData;
//   const WeatherInfoWidget({super.key, required this.weatherData});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         SvgPicture.asset('assets/weather_icons/${weatherData.iconCode}.svg', width: 100),
//         const SizedBox(height: 16),
//         Text(weatherData.city, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
//         Text(weatherData.description, style: const TextStyle(fontSize: 16)),
//         const SizedBox(height: 16),
//         Text('${weatherData.temperature.toStringAsFixed(1)}°C', style: const TextStyle(fontSize: 32)),
//         Text('Humidity: ${weatherData.humidity}%', style: const TextStyle(fontSize: 16)),
//       ],
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:weather_app/models/weather_data.dart';

class WeatherInfoWidget extends StatelessWidget {
  final WeatherData weatherData;
  const WeatherInfoWidget({super.key, required this.weatherData});

  Widget _buildWeatherIcon() {
    return SvgPicture.asset(
      'assets/weather_icons/${weatherData.iconCode}.svg',
      width: 100,
      height: 100,
      placeholderBuilder: (context) => Image.network(
        'https://openweathermap.org/img/wn/${weatherData.iconCode}@2x.png',
        width: 100,
        height: 100,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildWeatherIcon(),
        const SizedBox(height: 16),
        Text(weatherData.city, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text(weatherData.description, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 16),
        Text('${weatherData.temperature.toStringAsFixed(1)}°C', style: const TextStyle(fontSize: 32)),
        Text('Humidity: ${weatherData.humidity}%', style: const TextStyle(fontSize: 16)),
      ],
    );
  }
}