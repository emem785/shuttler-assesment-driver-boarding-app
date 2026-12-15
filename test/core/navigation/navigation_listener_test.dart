import 'package:driver_boarding_app/core/navigation/navigation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

sealed class _CounterState {
  const _CounterState();
}

final class _CounterIdle extends _CounterState {
  const _CounterIdle();
}

final class _CounterReady extends _CounterState {
  const _CounterReady(this.value);

  final int value;
}

class _TestCubit extends Cubit<_CounterState> {
  _TestCubit() : super(const _CounterIdle());

  void emitReady(int value) => emit(_CounterReady(value));
  void emitIdle() => emit(const _CounterIdle());
}

sealed class _FakeNavEvent extends NavigationEvent {
  const _FakeNavEvent();
}

final class _RecordedNavEvent extends _FakeNavEvent {
  const _RecordedNavEvent(this.value, this.log);

  final int value;
  final List<int> log;

  @override
  void execute(BuildContext context) {
    log.add(value);
  }
}

void main() {
  group('NavigationListener', () {
    testWidgets('executes event when BlocProvider cubit emits matching state', (
      tester,
    ) async {
      final executed = <int>[];
      final cubit = _TestCubit();
      addTearDown(cubit.close);

      final binder = StateNavigationBinder<_CounterState, _FakeNavEvent>()
        ..on<_CounterReady>((state) => _RecordedNavEvent(state.value, executed));

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<_TestCubit>.value(
            value: cubit,
            child: NavigationListener<_TestCubit, _CounterState>(
              binder: binder,
              child: const SizedBox.shrink(),
            ),
          ),
        ),
      );

      cubit.emitIdle();
      await tester.pump();
      expect(executed, isEmpty);

      cubit.emitReady(7);
      await tester.pump();
      expect(executed, [7]);
    });

    testWidgets('works with explicit bloc and infers generic parameters', (
      tester,
    ) async {
      final executed = <int>[];
      final cubit = _TestCubit();
      addTearDown(cubit.close);

      final binder = StateNavigationBinder<_CounterState, _FakeNavEvent>()
        ..on<_CounterReady>((state) => _RecordedNavEvent(state.value, executed));

      await tester.pumpWidget(
        MaterialApp(
          home: NavigationListener(
            bloc: cubit,
            binder: binder,
            child: const SizedBox.shrink(),
          ),
        ),
      );

      cubit.emitReady(42);
      await tester.pump();
      expect(executed, [42]);
    });

    testWidgets('respects rule-level when predicate and widget listenWhen', (
      tester,
    ) async {
      final executed = <int>[];
      final cubit = _TestCubit();
      addTearDown(cubit.close);

      final binder = StateNavigationBinder<_CounterState, _FakeNavEvent>()
        ..on<_CounterReady>(
          (state) => _RecordedNavEvent(state.value, executed),
          when: (previous, current) => previous is _CounterIdle,
        );

      await tester.pumpWidget(
        MaterialApp(
          home: NavigationListener(
            bloc: cubit,
            binder: binder,
            listenWhen: (_, current) =>
                current is! _CounterReady || current.value != 99,
            child: const SizedBox.shrink(),
          ),
        ),
      );

      cubit.emitReady(99);
      await tester.pump();
      expect(executed, isEmpty);

      cubit.emitReady(10);
      await tester.pump();
      expect(executed, isEmpty);

      cubit.emitIdle();
      await tester.pump();
      cubit.emitReady(10);
      await tester.pump();
      expect(executed, [10]);
    });

    testWidgets('does not re-execute navigation on parent widget rebuild', (
      tester,
    ) async {
      final executed = <int>[];
      final cubit = _TestCubit();
      addTearDown(cubit.close);

      final binder = StateNavigationBinder<_CounterState, _FakeNavEvent>()
        ..on<_CounterReady>((state) => _RecordedNavEvent(state.value, executed));

      Widget buildApp(String label) {
        return MaterialApp(
          home: NavigationListener(
            bloc: cubit,
            binder: binder,
            child: Text(label),
          ),
        );
      }

      await tester.pumpWidget(buildApp('first'));
      cubit.emitReady(1);
      await tester.pump();
      expect(executed, [1]);

      await tester.pumpWidget(buildApp('second'));
      await tester.pump();
      expect(executed, [1]);
    });
  });
}
