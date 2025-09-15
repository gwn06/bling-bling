import 'package:bling_bling/src/core/utils/functions.dart';
import 'package:bling_bling/src/core/utils/sp_helper.dart';
import 'package:bling_bling/src/core/utils/sp_strings.dart';
import 'package:bling_bling/src/dashboard/cubit/do_cubit.dart';
import 'package:bling_bling/src/dashboard/cubit/ph_level_cubit.dart';
import 'package:bling_bling/src/dashboard/cubit/temperature_level_cubit.dart';
import 'package:bling_bling/src/dashboard/cubit/turbidity_level_cubit.dart';
import 'package:bling_bling/src/dashboard/cubit/wifi_signal_cubit.dart';
import 'package:bling_bling/src/dashboard/widgets/do_card.dart';
import 'package:bling_bling/src/dashboard/widgets/header_card.dart';
import 'package:bling_bling/src/dashboard/widgets/ph_level_card.dart';
import 'package:bling_bling/src/dashboard/widgets/temperature_level_card.dart';
import 'package:bling_bling/src/dashboard/widgets/turbidity_card.dart';
import 'package:bling_bling/src/dashboard/widgets/water_level_card.dart';
import 'package:bling_bling/src/settings/settings_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vibration/vibration.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  late TextEditingController appbarController;
  var isDialogOpen = false;

  @override
  void initState() {
    appbarController = TextEditingController(
        text: SPHelper.sp.getString(SPStrings.appBarTitle) ??
            SPStrings.defaultAppBarTitle);
    super.initState();
  }

  @override
  void dispose() {
    appbarController.dispose();
    super.dispose();
  }

  Color wifiColor(int? state) {
    if (state == null) return Colors.red;
    if (state >= 60) return Colors.green;
    if (state >= 30) return Colors.orange;
    if (state <= 0) return Colors.grey;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    const cardHeight = 120.0;
    const cardWidth = 350.0;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: buildAppBarWidget(context, appbarController),
        actions: [
          BlocBuilder<WifiSignalCubit, int?>(
            builder: (context, state) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Icon(Icons.wifi, color: wifiColor(state)),
                  const SizedBox(width: 4),
                  Text(state?.toString() ?? "-"),
                ],
              ),
            ),
          ),
          IconButton.filled(
            style: ButtonStyle(
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            icon: Icon(
              Icons.settings,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
            onPressed: () {
              Navigator.restorablePushNamed(context, SettingsView.routeName);
            },
          ),
          const SizedBox(width: 8)
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 20),
              const HeaderCard(),
              const SizedBox(height: 8),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: LayoutBuilder(builder: (context, constraints) {
                  final isNarrow = constraints.maxWidth < 720;
                  final children = <Widget>[
                    SizedBox(
                      width: cardWidth,
                      height: cardHeight,
                      child: BlocBuilder<PHLevelCubit, double?>(
                          builder: (context, state) =>
                              PhLevelCard(phLevel: state)),
                    ),
                    SizedBox(height: isNarrow ? 8 : 0, width: isNarrow ? 0 : 8),
                    SizedBox(
                      width: cardWidth,
                      height: cardHeight,
                      child: BlocBuilder<TurbidityLevelCubit, double?>(
                          builder: (context, state) =>
                              TurbidityCard(turbidity: state)),
                    ),
                  ];

                  return isNarrow
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: children,
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: children,
                        );
                }),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: cardWidth,
                height: cardHeight,
                child: BlocBuilder<TemperatureLevelCubit, double?>(
                    builder: (context, state) =>
                        TemperatureLevelCard(temperature: state)),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: cardWidth,
                height: cardHeight,
                child: BlocBuilder<DoCubit, double?>(
                    builder: (context, state) => DoCard(doLevel: state)),
              ), 
              // BlocConsumer<WaterLevelCubit, double>(
              //     listener: (context, state) {
              //       _displayWarning(context, state);
              //     },
              //     builder: (context, state) => WaterLevelCard(distance: state)),
            ],
          ),
        ),
      ),
    );
  }

  void _displayWarning(BuildContext context, double distance) {
    final currentTankLevel = getTankLevelPercentage(distance);
    final currentTankLevelFloor = currentTankLevel.floor();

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

    final commands = [
      (selectedOperation1, switchTankLevel1, tankLevel1),
      (selectedOperation2, switchTankLevel2, tankLevel2)
    ];

    void checkAndShowWarning(
        LogicOperatorLabel operator, bool isSwitchEnabled, int level) {
      if (!isSwitchEnabled) return;

      final shouldShowWarning = switch (operator) {
        LogicOperatorLabel.greaterThanOrEqual => currentTankLevelFloor >= level,
        LogicOperatorLabel.greaterThan => currentTankLevelFloor > level,
        LogicOperatorLabel.lessThanOrEqual => currentTankLevelFloor <= level,
        LogicOperatorLabel.lessThan => currentTankLevelFloor < level,
        LogicOperatorLabel.equal => currentTankLevelFloor == level,
      };

      if (shouldShowWarning && !isDialogOpen) {
        _showWaterLevelWarningDialog(context, currentTankLevel, distance);
      }
    }

    for (final command in commands) {
      for (final operator in LogicOperatorLabel.values) {
        if (operator.value == command.$1) {
          checkAndShowWarning(operator, command.$2, command.$3);
          break;
        }
      }
    }
  }

  void _showWaterLevelWarningDialog(
      BuildContext context, double currentTankLevel, double distance) {
    isDialogOpen = true;

    Vibration.hasVibrator().then(
      (value) {
        if (value != null && value) {
          Vibration.hasCustomVibrationsSupport().then(
            (value) {
              if (value != null && value) {
                Vibration.vibrate(duration: 8000);
              } else {
                Vibration.vibrate();
              }
            },
          );
        }
      },
    );

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(Icons.warning,
                  size: 70, color: Theme.of(context).colorScheme.error),
              const Text(
                '🌊WATER LEVEL🌊 ',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '$distance cm | (${currentTankLevel.toStringAsFixed(1)})%',
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              FilledButton(
                onPressed: () {
                  isDialogOpen = false;
                  Vibration.cancel();
                  Navigator.pop(context);
                },
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    ).then((_) {
      isDialogOpen = false;
    });
  }

  InkWell buildAppBarWidget(
      BuildContext context, TextEditingController appbarController) {
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          showDragHandle: true,
          isScrollControlled: true,
          context: context,
          builder: (context) {
            return Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom),
              child: SingleChildScrollView(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Column(
                      children: [
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "App bar title",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          maxLength: 18,
                          controller: appbarController,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: "Title",
                          ),
                          maxLines: 1,
                          onChanged: (value) {
                            if (value.isEmpty) return;
                            setState(() {
                              appbarController.text = value;
                              SPHelper.sp
                                  .saveString(SPStrings.appBarTitle, value);
                            });
                          },
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                appbarController.text =
                                    SPStrings.defaultAppBarTitle;
                                SPHelper.sp.saveString(SPStrings.appBarTitle,
                                    SPStrings.defaultAppBarTitle);
                              });
                            },
                            child: const Text("Reset"),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
      child: Text(appbarController.text, style: const TextStyle(fontSize: 36)),
    );
  }
}
