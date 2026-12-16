import '../../../../../core/network/simulated_connectivity.dart';
import '../debug_local_datasource.dart';

class DebugLocalDataSourceImpl implements DebugLocalDataSource {
  const DebugLocalDataSourceImpl(this._connectivity);

  final SimulatedConnectivity _connectivity;

  @override
  bool get isOnline {
    return _connectivity.isOnline;
  }

  @override
  Future<void> setOnline(bool online) {
    return _connectivity.setOnline(online);
  }
}
