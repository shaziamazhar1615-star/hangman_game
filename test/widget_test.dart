
import 'package:flutter_test/flutter_test.dart';
import 'package:hangman_game/main.dart';

void main() {
  testWidgets('Hangman app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const HangmanApp());

    expect(find.text('HANGMAN'), findsOneWidget);
    expect(find.text('PLAY NOW  →'), findsOneWidget);
  });
}
