import 'package:flutter_test/flutter_test.dart';

import 'package:yalan_dedektifi/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const YalanDedektifiApp());
    await tester.pump();

    // Uygulama başarıyla başlıyor mu kontrol et
    expect(find.byType(YalanDedektifiApp), findsOneWidget);
  });
}
