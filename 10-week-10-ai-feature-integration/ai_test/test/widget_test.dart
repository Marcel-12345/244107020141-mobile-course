import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_test/ai/ai_service.dart';
import 'package:ai_test/features/chat_screen.dart';

void main() {
  testWidgets('shows streaming response and loading indicator', (
    WidgetTester tester,
  ) async {
    final service = _FakeAiService();
    await tester.pumpWidget(MaterialApp(home: ChatScreen(aiService: service)));

    await tester.enterText(find.byType(TextField), 'Halo AI');
    await tester.tap(find.byTooltip('Kirim pesan'));
    await tester.pump();

    expect(find.text('Halo AI'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    service.controller.add('Halo');
    await tester.pump();
    expect(find.text('Halo'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    service.controller.add(' juga!');
    await tester.pump();
    expect(find.text('Halo juga!'), findsOneWidget);

    await service.controller.close();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}

class _FakeAiService extends AiService {
  final controller = StreamController<String>();

  @override
  Stream<String> askStream(String question) => controller.stream;
}
