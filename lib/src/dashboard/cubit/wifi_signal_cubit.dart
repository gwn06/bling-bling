import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WifiSignalCubit extends Cubit<int?> {
  WifiSignalCubit() : super(null);

  StreamSubscription<DatabaseEvent>? _subscription;

  void wifiSignalSubscription() {
    DatabaseReference distanceRef =
        FirebaseDatabase.instance.ref('piproject/user1/wifi');

    distanceRef.onValue.listen((DatabaseEvent event) {
      if (event.snapshot.exists) {
        final raw = event.snapshot.value;
        final data = raw is num ? raw.toInt() : int.parse(raw.toString());

        emit(data);
      }
    });
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
