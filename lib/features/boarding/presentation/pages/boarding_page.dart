import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/di/locator.dart';
import '../../domain/repositories/boarding_repository.dart';
import '../cubit/boarding_cubit.dart';
import '../cubit/boarding_state.dart';
import '../widgets/boarding_code_entry.dart';
import '../widgets/boarding_last_strip.dart';
import '../widgets/boarding_outcome_overlay.dart';
import '../widgets/boarding_scanner_view.dart';

@RoutePage()
class BoardingPage extends StatelessWidget {
  const BoardingPage({
    required this.tripId,
    required this.stopName,
    required this.boardedCount,
    required this.totalCount,
    super.key,
  });

  final String tripId;
  final String stopName;
  final int boardedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BoardingCubit(
        repository: Locator.get<BoardingRepository>(),
      )..start(
          tripId: tripId,
          stopName: stopName,
          boardedCount: boardedCount,
          totalCount: totalCount,
        ),
      child: Scaffold(
        backgroundColor: DesignColors.ground,
        resizeToAvoidBottomInset: true,
        body: SafeArea(child: const _BoardingBody()),
      ),
    );
  }
}

class _BoardingBody extends StatefulWidget {
  const _BoardingBody();

  @override
  State<_BoardingBody> createState() {
    return _BoardingBodyState();
  }
}

class _BoardingBodyState extends State<_BoardingBody> {
  late final MobileScannerController _scannerController;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BoardingCubit>();
    return Stack(
      children: [
        SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BoardingHeader(scannerController: _scannerController),
              const SizedBox(height: 14),
              BlocBuilder<BoardingCubit, BoardingState>(
                builder: (context, state) {
                  return BoardingScannerView(
                    controller: _scannerController,
                    stopName: cubit.stopName,
                    boardedCount: cubit.boardedCount,
                    totalCount: cubit.totalCount,
                    onDetect: state is BoardingProcessing
                        ? (_) {}
                        : cubit.submitCode,
                  );
                },
              ),
              const SizedBox(height: 12),
              BlocBuilder<BoardingCubit, BoardingState>(
                buildWhen: (previous, next) {
                  return next is BoardingReady || next is BoardingProcessing;
                },
                builder: (context, state) {
                  final lastResult = state is BoardingReady
                      ? state.lastResult
                      : null;
                  if (lastResult == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: BoardingLastStrip(result: lastResult),
                  );
                },
              ),
              const SizedBox(height: 4),
              BlocBuilder<BoardingCubit, BoardingState>(
                builder: (context, state) {
                  return BoardingCodeEntry(
                    enabled: state is! BoardingProcessing,
                    onSubmit: cubit.submitCode,
                  );
                },
              ),
            ],
          ),
        ),
        BlocBuilder<BoardingCubit, BoardingState>(
          buildWhen: (previous, next) {
            return (previous is BoardingOutcome) != (next is BoardingOutcome);
          },
          builder: (context, state) {
            if (state is! BoardingOutcome) return const SizedBox.shrink();
            return BoardingOutcomeOverlay(
              key: ValueKey(state.result),
              result: state.result,
              onDismiss: cubit.dismissOutcome,
            );
          },
        ),
      ],
    );
  }
}

class _BoardingHeader extends StatelessWidget {
  const _BoardingHeader({required this.scannerController});

  final MobileScannerController scannerController;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => context.router.pop(),
          child: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: DesignColors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.close, size: 20, color: DesignColors.ink),
          ),
        ),
        Text(
          'Board riders',
          style: DesignFonts.displayStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        ValueListenableBuilder<MobileScannerState>(
          valueListenable: scannerController,
          builder: (context, state, _) {
            final torchOn = state.torchState == TorchState.on;
            return GestureDetector(
              onTap: () => scannerController.toggleTorch(),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: torchOn ? DesignColors.ink : DesignColors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  torchOn
                      ? Icons.flashlight_on_rounded
                      : Icons.flashlight_off_rounded,
                  size: 20,
                  color: torchOn ? DesignColors.white : DesignColors.ink,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
