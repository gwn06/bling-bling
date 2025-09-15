import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TurbidityLevelCubit extends Cubit<double?> {
  TurbidityLevelCubit() : super(null);

  StreamSubscription<DatabaseEvent>? _subscription;

  void turbiditySubscription() {
    DatabaseReference distanceRef =
        FirebaseDatabase.instance.ref('piproject/user1/turbidity');

    distanceRef.onValue.listen((DatabaseEvent event) {
      if (event.snapshot.exists) {
        final data = (event.snapshot.value as num).toDouble();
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
