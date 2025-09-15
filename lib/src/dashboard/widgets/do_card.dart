import 'package:flutter/material.dart';

class DoCard extends StatelessWidget {
  const DoCard({super.key, required this.doLevel});

  final double? doLevel;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          color: Colors.blueGrey),
      width: 350,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

          Text(
            "Dissolved Oxygen",
            style: TextStyle(fontSize: 22, color: Colors.white),
          ),
          Icon(Icons.water_drop_outlined, size: 28, color: Colors.white),
            ],
          ),
          Text(
            "${doLevel?.toStringAsFixed(2) ?? "-"} mg/L",
            style: const TextStyle(fontSize: 28, color: Colors.white),
          ),
        ],
      ),
    );
  }
}