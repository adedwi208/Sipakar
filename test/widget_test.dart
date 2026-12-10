import 'package:flutter_test/flutter_test.dart';

import 'package:sipakar/main.dart';

void main() {
  testWidgets('Aplikasi menampilkan nama NEXTSTEP di halaman login',
      (WidgetTester tester) async {
    await tester.pumpWidget(const NextStepApp());

    expect(find.text('NEXTSTEP'), findsOneWidget);
    expect(find.text('Selamat Datang!'), findsOneWidget);
  });
}
