import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class RejectedEventsPage extends StatelessWidget {
  const RejectedEventsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('RejectedEventsPage')),
    );
  }
}
