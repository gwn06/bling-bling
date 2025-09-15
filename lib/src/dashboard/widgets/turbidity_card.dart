import 'package:flutter/material.dart';

class TurbidityCard extends StatelessWidget {
  const TurbidityCard({super.key, required this.turbidity});

  final double? turbidity;

  @override
  Widget build(BuildContext context) {
    final turbidityColor = getTurbidityColor(context, turbidity);
    final textColor = turbidityColor.computeLuminance() > 0.5
        ? Colors.black
        : Colors.white;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: getTurbidityColor(context, turbidity),
      ),
      width: 350,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
           Text(
            "Turbidity",
            style: TextStyle(fontSize: 22, color: textColor),
          ),
          Text(
            "${getTurbidityText(turbidity)} NTU",
            style:  TextStyle(fontSize: 28, color: textColor),
          ),
        ],
      ),
    );
  }


    String getTurbidityText(double? turbidity) {
    if (turbidity != null && turbidity >= 0) {
      return turbidity.toStringAsFixed(2);
    }
    return "-";
  }




  Color getTurbidityColor(BuildContext context, double? turbidity) {
    if (turbidity == null) {
      return Theme.of(context).colorScheme.surfaceContainer;
    } else if (turbidity < 10) {
      return const Color(0xFFFFFFFF);
    } else if (turbidity <= 50) {
      return const Color(0xF2FFE2D3);
    } else if (turbidity <= 150) {
      return const Color(0xFFFFD296);
    } else if (turbidity <= 200) {
      return const Color(0xFFE3AE5E);
    } else if (turbidity <= 250) {
      return const Color(0xFFB38947);
    } else if (turbidity > 250) {
      return const Color(0x76FFA127);
    } else {
      return Theme.of(context).colorScheme.surfaceContainer;
    }
  }
}
