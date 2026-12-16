abstract interface class DebugLocalDataSource {
  bool get isOnline;

  Future<void> setOnline(bool online);
}
