import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/di/locator.dart';
import '../../../../core/navigation/navigation.dart';
import '../../domain/repositories/stop_departure_repository.dart';
import '../cubit/stop_departure_cubit.dart';
import '../cubit/stop_departure_state.dart';
import '../navigation/stop_departure_navigation_event.dart';
import '../widgets/stop_departure_actions.dart';
import '../widgets/stop_departure_header.dart';
import '../widgets/stop_departure_rider_list.dart';

@RoutePage()
class StopDeparturePage extends StatelessWidget {
  const StopDeparturePage({required this.tripId, super.key});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        return StopDepartureCubit(
          repository: Locator.get<StopDepartureRepository>(),
        )..start(tripId);
      },
      child: NavigationListener<StopDepartureCubit, StopDepartureState>(
        binder: StopDepartureNavigationEvent.bind(),
        child: Scaffold(
          backgroundColor: DesignColors.ground,
          body: SafeArea(child: _StopDepartureBody(tripId: tripId)),
        ),
      ),
    );
  }
}

class _StopDepartureBody extends StatelessWidget {
  const _StopDepartureBody({required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StopDepartureCubit>();
    return BlocBuilder<StopDepartureCubit, StopDepartureState>(
      buildWhen: (_, next) {
        return next is StopDepartureInitial ||
            next is StopDepartureReady ||
            next is StopDepartureLoadFailure;
      },
      builder: (context, state) {
        return switch (state) {
          StopDepartureReady() => _ReadyContent(state: state, cubit: cubit),
          StopDepartureLoadFailure() => _LoadFailure(
            message: state.message,
            onRetry: () {
              cubit.start(tripId);
            },
            onBack: cubit.cancel,
          ),
          _ => const Center(child: CircularProgressIndicator()),
        };
      },
    );
  }
}

class _ReadyContent extends StatelessWidget {
  const _ReadyContent({required this.state, required this.cubit});

  final StopDepartureReady state;
  final StopDepartureCubit cubit;

  @override
  Widget build(BuildContext context) {
    final departure = state.departure;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StopDepartureHeader(
            departure: departure,
            noShowCount: state.noShowCount,
          ),
          if (departure.unboarded.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Tick anyone who didn’t turn up. Untick a rider you know is '
              'still coming.',
              style: DesignFonts.displayStyle(
                fontSize: 15,
                height: 1.4,
                color: DesignColors.greyDim,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Expanded(
            child: StopDepartureRiderList(
              riders: departure.unboarded,
              isSelected: state.isSelected,
              onToggle: state.isSubmitting ? null : cubit.toggleRider,
            ),
          ),
          const SizedBox(height: 16),
          StopDepartureActions(
            waitingCount: departure.unboarded.length,
            noShowCount: state.noShowCount,
            isSubmitting: state.isSubmitting,
            errorMessage: state.errorMessage,
            onConfirm: cubit.confirm,
            onCancel: cubit.cancel,
          ),
        ],
      ),
    );
  }
}

class _LoadFailure extends StatelessWidget {
  const _LoadFailure({
    required this.message,
    required this.onRetry,
    required this.onBack,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Can’t leave this stop',
              style: DesignFonts.displayStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: DesignFonts.displayStyle(
                fontSize: 14,
                color: DesignColors.grey,
              ),
            ),
            const SizedBox(height: 16),
            CtaPill.primary(label: 'Try again', onPressed: onRetry),
            const SizedBox(height: 10),
            CtaPill.secondary(label: 'Back', height: 48, onPressed: onBack),
          ],
        ),
      ),
    );
  }
}
