import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class StopDeparturePage extends StatelessWidget {
  const StopDeparturePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('StopDeparturePage')),
    );
  }
}
