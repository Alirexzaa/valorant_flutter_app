import 'dart:developer' as developer;

import 'package:flutter_bloc/flutter_bloc.dart';

class AppBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);

    developer.log(
      '${bloc.runtimeType} changed: ${change.nextState}',
      name: 'AppBlocObserver',
    );
  }

  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);

    developer.log(
      '${bloc.runtimeType} received event: ${event.runtimeType}',
      name: 'AppBlocObserver',
    );
  }
}
