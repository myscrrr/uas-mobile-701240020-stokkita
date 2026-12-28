import 'package:flutter_test/flutter_test.dart';
import 'package:stok/main.dart';

void main() {
  testWidgets('StokKita app berjalan', (WidgetTester tester) async {
    await tester.pumpWidget(const StokKitaApp());

    expect(find.text('StokKita'), findsOneWidget);
  });
}