// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:weather_app/bloc/weather_bloc/weather_bloc.dart';
// import 'package:weather_app/bloc/weather_bloc/weather_event.dart';
// import 'package:weather_app/bloc/weather_bloc/weather_state.dart';
// import 'package:weather_app/bloc/location_bloc/location_bloc.dart';
// import 'package:weather_app/bloc/location_bloc/location_state.dart';
// import 'package:weather_app/screen/location_picker_screen.dart';
// import 'package:weather_app/ui/widgets/error_widget_custom.dart';
// import 'package:weather_app/ui/widgets/loading_widget.dart';
// import 'package:weather_app/ui/widgets/weather_info_widget.dart';

// class HomeScreen extends StatelessWidget {
//   const HomeScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Weather App')),
//       body: BlocListener<LocationBloc, LocationState>(
//         listener: (context, locationState) {
//           context.read<WeatherBloc>().add(
//             FetchWeather(locationState.latitude, locationState.longitude),
//           );
//         },
//         child: BlocBuilder<WeatherBloc, WeatherState>(
//           builder: (context, state) {
//             if (state is WeatherLoading) {
//               return const LoadingWidget();
//             } else if (state is WeatherLoaded) {
//               return WeatherInfoWidget(weatherData: state.data);
//             } else if (state is WeatherError) {
//               return ErrorWidgetCustom(
//                 message: state.message,
//                 onRetry: () {
//                   final locationState = context.read<LocationBloc>().state;
//                   context.read<WeatherBloc>().add(
//                     FetchWeather(
//                       locationState.latitude,
//                       locationState.longitude,
//                     ),
//                   );
//                 },
//               );
//             }
//             return const Center(
//               child: Text('Select a location to get weather'),
//             );
//           },
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         child: const Icon(Icons.location_on),
//         onPressed: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (_) => LocationPickerScreen()),
//           );
//         },
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/bloc/weather_bloc/weather_bloc.dart';
import 'package:weather_app/bloc/weather_bloc/weather_event.dart';
import 'package:weather_app/bloc/weather_bloc/weather_state.dart';
import 'package:weather_app/bloc/location_bloc/location_bloc.dart';
import 'package:weather_app/bloc/location_bloc/location_state.dart';
import 'package:weather_app/screen/location_picker_screen.dart';
import 'package:weather_app/ui/widgets/error_widget_custom.dart';
import 'package:weather_app/ui/widgets/loading_widget.dart';
import 'package:weather_app/ui/widgets/weather_info_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Weather App'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF73C8A9), Color(0xFF373B44)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: BlocListener<LocationBloc, LocationState>(
          listener: (context, locationState) {
            context.read<WeatherBloc>().add(
              FetchWeather(locationState.latitude, locationState.longitude),
            );
          },
          child: BlocBuilder<WeatherBloc, WeatherState>(
            builder: (context, state) {
              if (state is WeatherLoading) {
                return const Center(child: LoadingWidget());
              } else if (state is WeatherLoaded) {
                return Center(
                  child: Card(
                    elevation: 12,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    margin: const EdgeInsets.all(20),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          WeatherInfoWidget(weatherData: state.data),
                          const SizedBox(height: 20),
                          Text(
                            "Updated just now",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              } else if (state is WeatherError) {
                return Center(
                  child: ErrorWidgetCustom(
                    message: state.message,
                    onRetry: () {
                      final locationState = context.read<LocationBloc>().state;
                      context.read<WeatherBloc>().add(
                        FetchWeather(
                          locationState.latitude,
                          locationState.longitude,
                        ),
                      );
                    },
                  ),
                );
              }
              return const Center(
                child: Text(
                  '🌍 Select a location to get weather',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        icon: const Icon(Icons.location_on),
        label: const Text("Pick Location"),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => LocationPickerScreen()),
          );
        },
      ),
    );
  }
}
