import 'package:flutter_test/flutter_test.dart';
import 'package:keb_atay/main.dart';

void main() {
  testWidgets('App boots to splash', (WidgetTester tester) async {
    await tester.pumpWidget(const KebAtayApp());
    expect(find.text('AtayGames'), findsOneWidget);
  });
}
