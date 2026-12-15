import 'navigation_event.dart';

typedef NavigationEventMapper<T, E extends NavigationEvent> =
    E? Function(T state);

typedef NavigationTransitionPredicate<S, T extends S> =
    bool Function(S previous, T current);

abstract interface class NavigationBinder<S> {
  NavigationEvent? resolve(S current, {S? previous});
}

class StateNavigationBinder<S, E extends NavigationEvent>
    implements NavigationBinder<S> {
  final List<_NavigationBindingRule<S, E>> _rules = [];

  StateNavigationBinder<S, E> on<T extends S>(
    NavigationEventMapper<T, E> mapper, {
    NavigationTransitionPredicate<S, T>? when,
  }) {
    _rules.add(
      _NavigationBindingRule<S, E>(
        matches: (state) => state is T,
        hasCondition: when != null,
        shouldBind: (previous, current) {
          if (current is! T) return false;
          return when == null || when(previous, current);
        },
        resolve: (state) => state is T ? mapper(state) : null,
      ),
    );
    return this;
  }

  @override
  E? resolve(S current, {S? previous}) {
    for (final rule in _rules) {
      if (!rule.matches(current)) continue;
      if (rule.hasCondition) {
        if (previous == null || !rule.shouldBind(previous, current)) {
          continue;
        }
      }
      final event = rule.resolve(current);
      if (event != null) return event;
    }
    return null;
  }
}

class _NavigationBindingRule<S, E extends NavigationEvent> {
  const _NavigationBindingRule({
    required this.matches,
    required this.hasCondition,
    required this.shouldBind,
    required this.resolve,
  });

  final bool Function(S state) matches;
  final bool hasCondition;
  final bool Function(S previous, S current) shouldBind;
  final E? Function(S state) resolve;
}
