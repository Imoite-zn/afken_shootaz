import 'dart:ui';

import 'package:afken_shootaz/levels/level_def.dart';
import 'package:afken_shootaz/main.dart';
import 'package:afken_shootaz/progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('menu opens the safari map with level 1 unlocked', (tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final progress = await Progress.load();
    await tester.pumpWidget(AfkenApp(progress: progress));
    expect(find.text('AFKEN SHOOTAZ'), findsWidgets);

    await tester.tap(find.text('ANZA'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('SAFARI MAP'), findsWidgets);
    expect(find.text(levels.first.title), findsOneWidget);
  });

  test('progress unlocks the next level and keeps best stars', () async {
    final progress = await Progress.load();
    expect(progress.unlocked, 1);
    await progress.recordWin(1, stars: 2, score: 1500);
    expect(progress.unlocked, 2);
    await progress.recordWin(1, stars: 1, score: 900);
    expect(progress.stars(1), 2);
    expect(progress.bestScore(1), 1500);
    expect(progress.totalStars, 2);
  });
}
