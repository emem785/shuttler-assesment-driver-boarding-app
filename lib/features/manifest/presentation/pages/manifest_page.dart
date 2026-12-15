import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/navigation/navigation.dart';
import '../cubit/manifest_cubit.dart';
import '../cubit/manifest_state.dart';
import '../navigation/manifest_navigation_event.dart';

@RoutePage()
class ManifestPage extends StatelessWidget {
  const ManifestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ManifestCubit(),
      child: NavigationListener<ManifestCubit, ManifestState>(
        binder: ManifestNavigationEvent.bind(),
        child: const Scaffold(
          body: Center(child: Text('ManifestPage')),
        ),
      ),
    );
  }
}
