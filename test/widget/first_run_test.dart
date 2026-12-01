import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:little_bumpy/core/theme/palette.dart';
import 'package:little_bumpy/domain/models/app_state.dart';
import 'package:little_bumpy/domain/models/care_models.dart';
import 'package:little_bumpy/presentation/screens/first_run_screen.dart';

void main() {
  group('FirstRunScreen 3-Step Onboarding tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    Widget wrap(AppState state) => MaterialApp(
      theme: ThemeData(extensions: const [AppPalette.halloween]),
      home: FirstRunScreen(state: state),
    );

    testWidgets('Step 1 renders welcome, mom name, stage toggle, and Continue', (
      tester,
    ) async {
      final state = await AppState.load();
      await tester.pumpWidget(wrap(state));
      await tester.pump();

      expect(find.text('"Hi Mom! What should I call you?"'), findsOneWidget);
      expect(find.text('Your Name (e.g. Priya, Rachel)'), findsOneWidget);
      expect(find.text('Expecting Mom'), findsOneWidget);
      expect(find.text('New Mom'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('advances smoothly through Steps 1 -> 2 -> 3 for New Mom', (
      tester,
    ) async {
      final state = await AppState.load();
      await tester.pumpWidget(wrap(state));
      await tester.pump();

      await tester.ensureVisible(find.text('New Mom'));
      await tester.tap(find.text('New Mom'));
      await tester.pump();
      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text("Baby's Name & Age"), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);

      await tester.ensureVisible(find.text('Next'));
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Daily Care Setup'), findsOneWidget);
      expect(find.text('Meet Baby'), findsOneWidget);
    });

    testWidgets('AppState defaults and completeOnboarding persist properly', (
      tester,
    ) async {
      final state = await AppState.load();
      expect(state.babyDisplayName, 'Little Boo');
      expect(state.isFirstRun, isTrue);

      await state.completeOnboarding(
        momName: 'Priya',
        stage: MomStage.expecting,
        nickname: 'Pumpkin',
        dueDate: DateTime.now().add(const Duration(days: 154)),
        babyAgeMonths: 0,
        potions: PotionMed.defaultsFor(MomStage.expecting),
        waterGoal: 9,
      );

      expect(state.isFirstRun, isFalse);
      expect(state.momDisplayName, 'Priya');
      expect(state.babyDisplayName, 'Pumpkin');
      expect(state.waterGoal, 9);
    });
  });
}
