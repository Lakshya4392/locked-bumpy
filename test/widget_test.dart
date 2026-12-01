import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:little_bumpy/core/theme/palette.dart';
import 'package:little_bumpy/domain/models/app_state.dart';
import 'package:little_bumpy/domain/models/care_models.dart';
import 'package:little_bumpy/presentation/screens/today_screen.dart';

void main() {
  group('TodayScreen Home Hub smoke tests', () {
    late AppState state;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'due_date_iso': '2027-04-01',
        'mom_name': 'Priya',
        'baby_nickname': 'Little Boo',
      });
      state = await AppState.load();
    });

    Widget wrap(Widget child, {bool halloween = true}) => MaterialApp(
      theme: ThemeData(
        extensions: [
          halloween ? AppPalette.halloween : AppPalette.everyday,
        ],
      ),
      home: Scaffold(body: child),
    );

    testWidgets('renders Halloween labels and inline progress', (tester) async {
      await tester.pumpWidget(wrap(TodayScreen(state: state)));
      await tester.pump();

      expect(find.text('Potions'), findsOneWidget);
      expect(find.text('Trick or Kick'), findsOneWidget);
      expect(find.text('Mood'), findsOneWidget);
      expect(find.text('0/8'), findsOneWidget);
    });

    testWidgets('Everyday mode uses Care & Meds instead of Potions', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(TodayScreen(state: state), halloween: false));
      await tester.pump();

      expect(find.text('Care & Meds'), findsOneWidget);
      expect(find.text('Baby Kicks'), findsOneWidget);
      expect(find.text('Potions'), findsNothing);
    });

    testWidgets('tapping Potions opens animated Water Glass sheet and updates water', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(TodayScreen(state: state)));
      await tester.pump();

      await tester.tap(find.text('Potions'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Moonlight Elixir'), findsOneWidget);
      expect(find.text('0 / 8 Glasses'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add_rounded).first);
      await tester.pump();

      expect(state.waterCount, 1);
    });

    testWidgets('tapping Trick or Kick opens 2-part sheet and increments kicks', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(TodayScreen(state: state)));
      await tester.pump();

      await tester.tap(find.text('Trick or Kick'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text(' Kicks'), findsOneWidget);
      await tester.tap(find.text('TAP'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(state.kickCount, 1);
      expect(find.text('1'), findsAtLeastNWidgets(1));
    });

    testWidgets('mood check-in updates character state and speech bubble', (
      tester,
    ) async {
      await state.setMoodAndCraving(BabyMood.tired, '');
      await tester.pumpWidget(wrap(TodayScreen(state: state)));
      await tester.pump();

      expect(state.characterState, BabyCharacterState.sleepy);
      expect(find.textContaining('15-minute rest'), findsOneWidget);
    });
  });
}
