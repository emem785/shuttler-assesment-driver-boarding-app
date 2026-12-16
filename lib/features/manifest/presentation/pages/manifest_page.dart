import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/di/locator.dart';
import '../../../../core/navigation/navigation.dart';
import '../../../../core/network/refresh_signals.dart';
import '../../domain/repositories/manifest_repository.dart';
import '../cubit/manifest_cubit.dart';
import '../cubit/manifest_state.dart';
import '../navigation/manifest_navigation_event.dart';
import '../widgets/manifest_content.dart';

const manifestTripId = 'trp_8F2K';

@RoutePage()
class ManifestPage extends StatelessWidget {
  const ManifestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        return ManifestCubit(
          repository: Locator.get<ManifestRepository>(),
          refreshRequests: Locator.get<RefreshSignals>().watch(),
        )..start(manifestTripId);
      },
      child: NavigationListener<ManifestCubit, ManifestState>(
        binder: ManifestNavigationEvent.bind(),
        child: Scaffold(
          backgroundColor: DesignColors.ground,
          body: SafeArea(child: const _ManifestBody(tripId: manifestTripId)),
        ),
      ),
    );
  }
}

class _ManifestBody extends StatelessWidget {
  const _ManifestBody({required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ManifestCubit>();
    return BlocBuilder<ManifestCubit, ManifestState>(
      buildWhen: (_, next) {
        return next is ManifestInitial ||
            next is ManifestLoaded ||
            next is ManifestLoadFailure;
      },
      builder: (context, state) {
        return switch (state) {
          ManifestLoaded() => ManifestContent(
            state: state,
            onSyncTap: cubit.openSyncQueue,
            onDebugLongPress: cubit.openDebugPanel,
            onDismissUpdate: cubit.dismissUpdate,
            onLeaveStop: () {
              cubit.openStopDeparture(tripId);
            },
            onScan: () {
              cubit.openBoarding(tripId);
            },
          ),
          ManifestLoadFailure() => _LoadFailure(
            message: state.message,
            onRetry: cubit.refresh,
          ),
          _ => const Center(child: CircularProgressIndicator()),
        };
      },
    );
  }
}

class _LoadFailure extends StatelessWidget {
  const _LoadFailure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Manifest unavailable',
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
          ],
        ),
      ),
    );
  }
}
