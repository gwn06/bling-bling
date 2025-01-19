import 'package:bling_bling/src/core/utils/functions.dart';
import 'package:bling_bling/src/core/utils/sp_helper.dart';
import 'package:bling_bling/src/core/utils/sp_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gauge_indicator/gauge_indicator.dart';

enum LogicOperatorLabel {
  greaterThanOrEqual(label: "Greater than or equal", value: ">="),
  greaterThan(label: "Greater than ", value: ">"),
  lessThanOrEqual(label: "Less than or equal", value: "<="),
  lessThan(label: "Less than ", value: "<"),
  equal(label: "Equal", value: "==");

  const LogicOperatorLabel({required this.label, required this.value});

  final String label;
  final String value;
}

class WaterLevelCard extends StatefulWidget {
  const WaterLevelCard({super.key, required this.distance});
  final double distance;

  @override
  State<WaterLevelCard> createState() => _WaterLevelCardState();
}

class _WaterLevelCardState extends State<WaterLevelCard> {
  var selectedOperation1 =
      SPHelper.sp.getString(SPStrings.selectedLogicalOperation1) ??
          LogicOperatorLabel.lessThanOrEqual.value;
  var selectedOperation2 =
      SPHelper.sp.getString(SPStrings.selectedLogicalOperation2) ??
          LogicOperatorLabel.greaterThanOrEqual.value;
  var tankLevel1 = SPHelper.sp.getInt(SPStrings.tankLevel1) ?? 7;
  var tankLevel2 = SPHelper.sp.getInt(SPStrings.tankLevel2) ?? 95;
  var switchTankLevel1 =
      SPHelper.sp.getBool(SPStrings.switchTankLevel1) ?? false;
  var switchTankLevel2 =
      SPHelper.sp.getBool(SPStrings.switchTankLevel2) ?? false;

  late TextEditingController appbarController;
  late TextEditingController headerInfoController;
  late TextEditingController emptyTankController;
  late TextEditingController fullTankController;
  late TextEditingController tankLevel1Controller;
  late TextEditingController tankLevel2Controller;

  @override
  void initState() {
    emptyTankController = TextEditingController(
        text: (SPHelper.sp.getDouble(SPStrings.waterDistanceEmpty) ?? 0)
            .toString());
    fullTankController = TextEditingController(
        text: (SPHelper.sp.getDouble(SPStrings.waterDistanceFull) ?? 0)
            .toString());
    tankLevel1Controller = TextEditingController(
        text: (SPHelper.sp.getInt(SPStrings.tankLevel1) ?? 7).toString());
    tankLevel2Controller = TextEditingController(
        text: (SPHelper.sp.getInt(SPStrings.tankLevel2) ?? 95).toString());
    super.initState();
  }

  @override
  void dispose() {
    emptyTankController.dispose();
    fullTankController.dispose();
    tankLevel1Controller.dispose();
    tankLevel2Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tankLevel = getTankLevelPercentage(widget.distance);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: Theme.of(context).colorScheme.surfaceContainer,
      ),
      width: 350,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          buildAnimatedRadialGauge(tankLevel, context),
          const SizedBox(height: 4),
          Text(
            "Water Level Indicator",
            style: TextStyle(
              fontSize: 23,
              color: Theme.of(context).colorScheme.primaryContainer,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "${widget.distance} cm",
            style: TextStyle(
              fontSize: 28,
              color: Theme.of(context).colorScheme.primaryContainer,
            ),
          )
        ],
      ),
    );
  }

  void _showModalBottomSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        final operationsItems = [
          LogicOperatorLabel.equal,
          LogicOperatorLabel.greaterThan,
          LogicOperatorLabel.greaterThanOrEqual,
          LogicOperatorLabel.lessThan,
          LogicOperatorLabel.lessThanOrEqual,
        ];

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: StatefulBuilder(builder: (context, setSheetState) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    // mainAxisAlignment: MainAxisAlignment.center,
                    // mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Water Distance",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: emptyTankController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: "Empty tank",
                          suffixText: "cm",
                        ),
                        onChanged: (value) {
                          if (value.isEmpty) return;
                          var parsedValue = double.tryParse(value) ?? 0;
                          SPHelper.sp.saveDouble(
                              SPStrings.waterDistanceEmpty, parsedValue);
                        },
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: fullTankController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: "Full tank",
                          suffixText: "cm",
                        ),
                        onChanged: (value) {
                          if (value.isEmpty) return;
                          var parsedValue = double.tryParse(value) ?? 0;
                          SPHelper.sp.saveDouble(
                              SPStrings.waterDistanceFull, parsedValue);
                        },
                      ),
                      const SizedBox(height: 18),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Notification",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            flex: 4,
                            child: DropdownButton<String>(
                              value: selectedOperation1,
                              items: operationsItems
                                  .map(
                                    (item) => DropdownMenuItem<String>(
                                      value: item.value,
                                      child: Text(item.label),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                setSheetState(() {
                                  selectedOperation1 = value!;
                                  SPHelper.sp.saveString(
                                      SPStrings.selectedLogicalOperation1,
                                      value);
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            flex: 2,
                            child: TextField(
                              controller: tankLevel1Controller,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9]')),
                                // Allow only digits
                              ],
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                labelText: "Tank level",
                                suffixText: "%",
                              ),
                              onChanged: (value) {
                                if (value.isEmpty) return;
                                var parsedValue = int.tryParse(value) ?? 0;
                                SPHelper.sp
                                    .saveInt(SPStrings.tankLevel1, parsedValue);
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Flexible(
                              flex: 1,
                              child: Switch(
                                value: switchTankLevel1,
                                onChanged: (value) {
                                  setSheetState(() {
                                    switchTankLevel1 = value;
                                    SPHelper.sp.saveBool(
                                        SPStrings.switchTankLevel1, value);
                                  });
                                },
                              ))
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            flex: 4,
                            child: DropdownButton<String>(
                              value: selectedOperation2,
                              items: operationsItems
                                  .map(
                                    (item) => DropdownMenuItem<String>(
                                      value: item.value,
                                      child: Text(item.label),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                setSheetState(() {
                                  selectedOperation2 = value!;
                                  SPHelper.sp.saveString(
                                      SPStrings.selectedLogicalOperation2,
                                      value);
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            flex: 2,
                            child: TextField(
                              controller: tankLevel2Controller,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9]')),
                                // Allow only digits
                              ],
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                labelText: "Tank level",
                                suffixText: "%",
                              ),
                              onChanged: (value) {
                                if (value.isEmpty) return;
                                var parsedValue = int.tryParse(value) ?? 0;
                                SPHelper.sp
                                    .saveInt(SPStrings.tankLevel2, parsedValue);
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Flexible(
                              flex: 1,
                              child: Switch(
                                value: switchTankLevel2,
                                onChanged: (value) {
                                  setSheetState(() {
                                    switchTankLevel2 = value;
                                    SPHelper.sp.saveBool(
                                        SPStrings.switchTankLevel2, value);
                                  });
                                },
                              ))
                        ],
                      ),
                      const SizedBox(height: 32)
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }

  InkWell buildAnimatedRadialGauge(double tankLevel, BuildContext context) {
    return InkWell(
      onTap: () => _showModalBottomSheet(context),
      child: AnimatedRadialGauge(
        duration: const Duration(seconds: 1),
        curve: Curves.elasticOut,
        radius: 120,
        value: tankLevel,
        axis: GaugeAxis(
            min: 0,
            max: 100,
            degrees: 260,
            progressBar: const GaugeBasicProgressBar(
                gradient: GaugeAxisGradient(colors: [
              Colors.deepPurpleAccent,
              Colors.blueAccent,
            ])),
            style: GaugeAxisStyle(
              segmentSpacing: 5,
              thickness: 25,
              blendColors: true,
              background: Theme.of(context).colorScheme.surface,
            ),
            segments: const [
              GaugeSegment(
                from: 0,
                to: 30,
                gradient:
                    GaugeAxisGradient(colors: [Colors.red, Colors.orange]),
              ),
              GaugeSegment(
                from: 30,
                to: 66.6,
                color: Colors.yellow,
              ),
              GaugeSegment(
                from: 66.6,
                to: 100,
                gradient:
                    GaugeAxisGradient(colors: [Colors.yellow, Colors.blue]),
              ),
            ]),
        builder: (context, child, value) {
          return Center(
            child: Text(
              "${value.toStringAsFixed(1)}%",
              style: TextStyle(
                fontSize: 35,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          );
        },
      ),
    );
  }
}
