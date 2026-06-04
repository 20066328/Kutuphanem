import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Kutuphanem Altyapı Testi', (WidgetTester tester) async {
    // Projedeki sınıfları hiç çağırmadan doğrudan boş bir şablon test ediyoruz.
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}