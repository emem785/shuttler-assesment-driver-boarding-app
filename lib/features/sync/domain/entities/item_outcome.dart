
sealed class ItemOutcome {
  const ItemOutcome();
}

final class ItemSucceeded extends ItemOutcome {
  const ItemSucceeded();
}

final class ItemRejected extends ItemOutcome {
  const ItemRejected(this.reason);

  final String reason;
}

final class ItemTransientFailure extends ItemOutcome {
  const ItemTransientFailure(this.error, {this.retryAfter});

  final String error;

  final Duration? retryAfter;
}

final class ItemReleased extends ItemOutcome {
  const ItemReleased();
}
