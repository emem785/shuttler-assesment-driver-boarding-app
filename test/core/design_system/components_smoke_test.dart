import 'package:driver_boarding_app/core/design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget host(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: Center(child: child),
      ),
    );
  }

  final variants = <String, Widget>{

    'StatusPill.boarded': const StatusPill.boarded(),
    'StatusPill.expected': const StatusPill.expected(),
    'StatusPill.added': const StatusPill.added(),
    'StatusPill.cancelled': const StatusPill.cancelled(),

    'ConnectionPill.offlineQueued': const ConnectionPill.offlineQueued(count: 3),
    'ConnectionPill.retrying': const ConnectionPill.retrying(),
    'ConnectionPill.lastSync': const ConnectionPill.lastSync(time: '07:52'),

    'CtaPill.primary': const CtaPill.primary(
      label: 'Scan to board',
      trailingIcon: Icons.qr_code,
    ),
    'CtaPill.secondary': const CtaPill.secondary(label: 'Leave stop'),
    'CtaPill.disabled': const CtaPill.disabled(label: 'Board rider'),

    'InfoStrip.update': const InfoStrip.update(message: '1 added, 1 cancelled.'),
    'InfoStrip.saved': const InfoStrip.saved(message: 'Saved on phone.'),
    'InfoStrip.tip': const InfoStrip.tip(message: 'Next stop in 4 minutes.'),

    'CodeCell.filled': const CodeCell.filled(char: 'K'),
    'CodeCell.empty': const CodeCell.empty(),
    'CodeCell.focused': const CodeCell.focused(),

    'ProgressRing.small': const ProgressRing.small(label: '40s'),
    'ProgressRing.medium': const ProgressRing.medium(count: 2),

    'StopNode.done': const StopNode.done(
      number: '2',
      name: 'Chevron',
      time: '07:30',
    ),
    'StopNode.current': const StopNode.current(
      number: '3',
      name: 'Ikota Gate',
      detail: '4 of 6 boarded',
    ),
    'StopNode.next': const StopNode.next(name: 'Lekki Phase 1', eta: '08:04'),
    'StopNode.last': const StopNode.last(name: 'Yaba', eta: '08:50'),

    'RiderRow.standard': const RiderRow.standard(
      name: 'Chiamaka',
      seat: '4A',
      status: StatusPill.boarded(),
    ),
    'RiderRow.cancelled': const RiderRow.cancelled(name: 'Bisi', seat: '8A'),
    'RiderRow.checkbox': const RiderRow.checkbox(
      name: 'Adaeze',
      seat: '7A',
      note: 'Booked 3 days ago',
    ),

    'AlertCard.rejection': const AlertCard.rejection(
      who: 'Tunde · 4B',
      when: '07:44',
      code: 'Booking cancelled.',
      detail: 'It was cancelled before you scanned it.',
      action: 'Check with dispatch before the next stop.',
    ),

    'StatTile.sage': const StatTile.sage(value: '4/6', label: 'This stop'),
    'StatTile.butter': const StatTile.butter(value: '12/26', label: 'Whole trip'),
    'StatTile.peach': const StatTile.peach(value: '3', label: 'Saved on phone'),

    'RoundIconButton.light': const RoundIconButton.light(icon: Icons.close),
    'RoundIconButton.dark': const RoundIconButton.dark(
      icon: Icons.directions_bus,
    ),
  };

  for (final entry in variants.entries) {
    testWidgets('${entry.key} builds without error', (tester) async {
      await tester.pumpWidget(host(entry.value));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('hook values reach the shared skeleton', (tester) async {
    await tester.pumpWidget(host(const StatusPill.boarded()));
    expect(find.text('Boarded'), findsOneWidget);

    await tester.pumpWidget(host(const CtaPill.primary(label: 'Scan to board')));
    expect(find.text('Scan to board'), findsOneWidget);

    await tester.pumpWidget(host(const ProgressRing.medium(count: 2)));
    expect(find.text('2'), findsOneWidget);
  });
}
