import 'package:bling_bling/src/dashboard/cubit/do_cubit.dart';
import 'package:bling_bling/src/dashboard/cubit/ph_level_cubit.dart';
import 'package:bling_bling/src/dashboard/cubit/temperature_level_cubit.dart';
import 'package:bling_bling/src/dashboard/cubit/turbidity_level_cubit.dart';
import 'package:bling_bling/src/dashboard/cubit/water_level_cubit.dart';
import 'package:bling_bling/src/dashboard/cubit/wifi_signal_cubit.dart';
import 'package:bling_bling/src/dashboard/view/view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  static const routeName = '/';

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(providers: [
      // BlocProvider(
      //   create: (context) => WaterLevelCubit()..waterLevelSubscription(),
      // ),
      BlocProvider(
        create: (context) =>
            TemperatureLevelCubit()..temperatureLevelSubscription(),
      ),
      BlocProvider(
        create: (context) => PHLevelCubit()..pHLevelSubscription(),
      ),
      BlocProvider(
        create: (context) => TurbidityLevelCubit()..turbiditySubscription(),
      ),
      BlocProvider(
        create: (context) => WifiSignalCubit()..wifiSignalSubscription(),
      ),
      BlocProvider(
        create: (context) => DoCubit()..doSubscription(),
      ),
    ], child: const DashboardView());
  }
}
