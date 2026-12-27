import 'package:flutter_test/flutter_test.dart';
import 'package:remote_ludo/app/app.dart';

void main() {
  testWidgets('home, setup and game screens open', (tester) async {
    await tester.pumpWidget(const LudoApp());
    await tester.tap(find.text('Play Ludo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start game'));
    await tester.pumpAndSettle();
    expect(find.text('Red to roll.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
