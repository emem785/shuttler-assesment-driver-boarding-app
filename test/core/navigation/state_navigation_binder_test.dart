import 'package:driver_boarding_app/core/navigation/navigation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

sealed class _TestState {
  const _TestState();
}

final class _IdleState extends _TestState {
  const _IdleState();
}

final class _DetailsState extends _TestState {
  const _DetailsState(this.id, {this.shouldNavigate = true});

  final String id;
  final bool shouldNavigate;
}

final class _ErrorState extends _TestState {
  const _ErrorState(this.code);

  final int code;
}

sealed class _TestNavEvent extends NavigationEvent {
  const _TestNavEvent();

  @override
  void execute(BuildContext context) {}
}

final class _OpenDetailsEvent extends _TestNavEvent {
  const _OpenDetailsEvent(this.id);

  final String id;
}

final class _OpenFallbackEvent extends _TestNavEvent {
  const _OpenFallbackEvent(this.tag);

  final String tag;
}

void main() {
  group('StateNavigationBinder', () {
    test('resolves matching state subtype to navigation event', () {
      final binder = StateNavigationBinder<_TestState, _TestNavEvent>()
        ..on<_DetailsState>((state) => _OpenDetailsEvent(state.id));

      final event = binder.resolve(const _DetailsState('trip-1'));

      expect(
        event,
        isA<_OpenDetailsEvent>().having((e) => e.id, 'id', 'trip-1'),
      );
    });

    test('returns null when no rule matches current state', () {
      final binder = StateNavigationBinder<_TestState, _TestNavEvent>()
        ..on<_DetailsState>((state) => _OpenDetailsEvent(state.id));

      expect(binder.resolve(const _IdleState()), isNull);
      expect(binder.resolve(const _ErrorState(500)), isNull);
    });

    test('falls through when an earlier rule returns null', () {
      final binder = StateNavigationBinder<_TestState, _TestNavEvent>()
        ..on<_DetailsState>(
          (state) =>
              state.shouldNavigate ? _OpenDetailsEvent(state.id) : null,
        )
        ..on<_DetailsState>((_) => const _OpenFallbackEvent('fallback'));

      final event = binder.resolve(
        const _DetailsState('trip-2', shouldNavigate: false),
      );

      expect(
        event,
        isA<_OpenFallbackEvent>().having((e) => e.tag, 'tag', 'fallback'),
      );
    });

    test('evaluates rules in registration order and returns first match', () {
      final binder = StateNavigationBinder<_TestState, _TestNavEvent>()
        ..on<_DetailsState>((_) => const _OpenFallbackEvent('first'))
        ..on<_TestState>((_) => const _OpenFallbackEvent('second'));

      final event = binder.resolve(const _DetailsState('trip-3'));

      expect(
        event,
        isA<_OpenFallbackEvent>().having((e) => e.tag, 'tag', 'first'),
      );
    });

    test('evaluates when predicate using previous and current states', () {
      final binder = StateNavigationBinder<_TestState, _TestNavEvent>()
        ..on<_DetailsState>(
          (state) => _OpenDetailsEvent(state.id),
          when: (previous, current) => previous is _IdleState,
        );

      expect(
        binder.resolve(
          const _DetailsState('trip-4'),
          previous: const _IdleState(),
        ),
        isA<_OpenDetailsEvent>().having((e) => e.id, 'id', 'trip-4'),
      );

      expect(
        binder.resolve(
          const _DetailsState('trip-4'),
          previous: const _DetailsState('trip-3'),
        ),
        isNull,
      );
    });

    test('skips conditional rules when previous state is omitted', () {
      final binder = StateNavigationBinder<_TestState, _TestNavEvent>()
        ..on<_DetailsState>(
          (state) => _OpenDetailsEvent(state.id),
          when: (previous, current) => previous is _IdleState,
        );

      expect(binder.resolve(const _DetailsState('trip-5')), isNull);
    });
  });
}
