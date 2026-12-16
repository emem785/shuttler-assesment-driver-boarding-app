import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/di/locator.dart';
import '../../domain/repositories/debug_repository.dart';
import '../cubit/debug_cubit.dart';
import '../cubit/debug_state.dart';
import '../widgets/debug_connection_card.dart';
import '../widgets/debug_header.dart';

@RoutePage()
class DebugPage extends StatelessWidget {
  const DebugPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        return DebugCubit(repository: Locator.get<DebugRepository>());
      },
      child: Scaffold(
        backgroundColor: DesignColors.ground,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DebugHeader(
                  onBack: () {
                    context.router.maybePop();
                  },
                ),
                const SizedBox(height: 12),
                BlocBuilder<DebugCubit, DebugState>(
                  builder: (context, state) {
                    return switch (state) {
                      DebugConnection(:final online) => DebugConnectionCard(
                        online: online,
                        onChanged: context.read<DebugCubit>().setOnline,
                      ),
                    };
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
