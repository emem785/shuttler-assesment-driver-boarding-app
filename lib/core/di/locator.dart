import 'package:get_it/get_it.dart';

abstract final class Locator {
  static GetIt get _getIt {
    return GetIt.instance;
  }

  static T get<T extends Object>({
    dynamic param1,
    dynamic param2,
    String? instanceName,
    Type? type,
  }) {
    return _getIt.get<T>(
      param1: param1,
      param2: param2,
      instanceName: instanceName,
      type: type,
    );
  }
}
