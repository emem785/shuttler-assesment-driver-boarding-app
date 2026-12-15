import 'dart:async';

import 'package:flutter/widgets.dart';

abstract class NavigationEvent {
  const NavigationEvent();

  FutureOr<void> execute(BuildContext context);
}
