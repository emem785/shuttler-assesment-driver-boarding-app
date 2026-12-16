abstract interface class DebugRepository {
  bool get isOnline;

  Future<void> setOnline(bool online);
}
