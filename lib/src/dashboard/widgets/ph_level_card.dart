import 'package:flutter/material.dart';

class PhLevelCard extends StatelessWidget {
  const PhLevelCard({super.key, required this.phLevel});

  final double? phLevel;

  @override
  Widget build(BuildContext context) {
    final phLevelColor = getpHLevelColor(context, phLevel);
    final brightness = ThemeData.estimateBrightnessForColor(phLevelColor);
    final textColor =
        (brightness == Brightness.light) ? Colors.black : Colors.white;
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          color: getpHLevelColor(context, phLevel)),
      width: 350,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "pH Level",
            style: TextStyle(fontSize: 22, color: textColor),
          ),
          Text(
            "${getpHLevelIcon(phLevel)} ${getpHLevelText(phLevel)}",
            style: TextStyle(fontSize: 28, color: textColor),
          ),
        ],
      ),
    );
  }

  String getpHLevelText(double? phLevel) {
    if (phLevel != null && phLevel >= 0) {
      return phLevel.toStringAsFixed(2);
    }
    return "-";
  }

  Color getpHLevelColor(BuildContext context, double? phLevel) {
    if (phLevel == null) return Theme.of(context).colorScheme.surfaceContainer;

    if (phLevel < 2) {
      return Colors.red;
    } else if (phLevel < 3) {
      return Colors.redAccent;
    } else if (phLevel < 4) {
      return Colors.pinkAccent;
    } else if (phLevel < 5) {
      return Colors.deepOrange;
    } else if (phLevel < 6) {
      return Colors.amber;
    } else if (phLevel < 7) {
      return Colors.yellow;
    } else if (phLevel < 8) {
      return Colors.lime;
    } else if (phLevel < 9) {
      return Colors.limeAccent;
    } else if (phLevel < 10) {
      return Colors.lightGreen;
    } else if (phLevel < 11) {
      return Colors.green;
    } else if (phLevel < 12) {
      return Colors.lightBlue;
    } else if (phLevel < 13) {
      return Colors.blue;
    } else if (phLevel < 14) {
      return Colors.deepPurpleAccent;
    } else if (phLevel < 15) {
      return Colors.deepPurple;
    } else {
      return Theme.of(context).colorScheme.surfaceContainer;
    }
  }

  String getpHLevelIcon(double? phLevel) {
    if (phLevel == null) return "-";
    if (phLevel < 2) {
      return "🔋";
    } else if (phLevel < 3) {
      return "🍋";
    } else if (phLevel < 4) {
      return "🍎";
    } else if (phLevel < 5) {
      return "🍅";
    } else if (phLevel < 6) {
      return "☕";
    } else if (phLevel < 7) {
      return "🥛";
    } else if (phLevel < 8) {
      return "💧";
    } else if (phLevel < 9) {
      return "🧃";
    } else if (phLevel < 10) {
      return "🧼";
    } else if (phLevel < 11) {
      return "🧴";
    } else if (phLevel < 12) {
      return "🧪";
    } else if (phLevel < 13) {
      return "🧴";
    } else if (phLevel < 14) {
      return "⚗️";
    } else {
      return "-";
    }
  }
}
