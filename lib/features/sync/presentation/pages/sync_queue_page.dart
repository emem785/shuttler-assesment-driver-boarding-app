import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/di/locator.dart';
import '../../../manifest/presentation/pages/manifest_page.dart';
import '../../domain/repositories/sync_repository.dart';
import '../cubit/sync_cubit.dart';
import '../cubit/sync_state.dart';
import '../widgets/sync_header.dart';
import '../widgets/sync_rejected_list.dart';
import '../widgets/sync_stat_row.dart';
import '../widgets/sync_summary_card.dart';

@RoutePage()
class SyncQueuePage extends StatelessWidget {
  const SyncQueuePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        return SyncCubit(repository: Locator.get<SyncRepository>())..start();
      },
      child: Scaffold(
        backgroundColor: DesignColors.ground,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SyncHeader(
                  tripId: manifestTripId,
                  onBack: () {
                    context.router.maybePop();
                  },
                ),
                const SizedBox(height: 12),
                const Expanded(child: _SyncBody()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SyncBody extends StatelessWidget {
  const _SyncBody();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SyncCubit>();
    return BlocBuilder<SyncCubit, SyncState>(
      builder: (context, state) {
        return switch (state) {
          SyncLoaded() => ListView(
            padding: EdgeInsets.zero,
            children: [
              SyncSummaryCard(
                snapshot: state.snapshot,
                online: state.online,
                onTryNow: cubit.syncNow,
              ),
              const SizedBox(height: 12),
              SyncStatRow(snapshot: state.snapshot),
              const SizedBox(height: 16),
              SyncRejectedList(
                failed: state.snapshot.failed,
                onRetry: cubit.retryFailed,
                onDiscard: cubit.discardFailed,
              ),
            ],
          ),
          _ => const Center(child: CircularProgressIndicator()),
        };
      },
    );
  }
}
