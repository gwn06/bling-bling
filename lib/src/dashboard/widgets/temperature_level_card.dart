import 'package:bling_bling/src/core/utils/functions.dart';
import 'package:flutter/material.dart';

class TemperatureLevelCard extends StatelessWidget {
  const TemperatureLevelCard({super.key, required this.temperature});
  final double? temperature;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: Theme.of(context).colorScheme.surfaceContainer,
      ),
      width: 350,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Temperature",
            style: TextStyle(fontSize: 22),
          ),
          Text(
            "${getTemperatureIcon(temperature)} ${getTemperatureText(temperature)}°C | ${celciusToFarenheight(temperature).toStringAsFixed(1)}°F",
            style: const TextStyle(fontSize: 28),
          ),
        ],
      ),
    );
  }
  
  String getTemperatureText(double? temperature) {
    if (temperature != null && temperature != -999) {
      return temperature.toStringAsFixed(1);
    }
    return "-";
  }

  String getTemperatureIcon(double? temperature) {
    if (temperature == null) return "-";
    if (temperature <= 0) {
      return "🥶"; // Icon for freezing temperature
    } else if (temperature > 0 && temperature <= 15) {
      return "☃️";
    } else if (temperature > 15 && temperature <= 20) {
      return "🧊";
    } else if (temperature > 20 && temperature <= 30) {
      return "☀️";
    } else if (temperature > 30 && temperature <= 40) {
      return "♨️";
    } else {
      return "🥵"; // Icon for extreme heat
    }
  }
}
