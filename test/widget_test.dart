import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:english_academy_app/core/services/kids_state_manager.dart';
import 'package:english_academy_app/data/models/kids_unit_model.dart';
import 'package:english_academy_app/main.dart';
import 'package:english_academy_app/presentation/screens/tracks/kids/letter_tracing_sketch_screen.dart';
import 'package:english_academy_app/presentation/widgets/kids_clay/kids_mascot_avatars.dart';
import 'package:english_academy_app/presentation/widgets/pin_morphing_box.dart';

void main() {
  testWidgets('App root renders LoginScreen with English Academy branding', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: EnglishAcademyApp(),
      ),
    );

    // Allow delayed animations and timers to settle cleanly
    await tester.pumpAndSettle();

    // Verify key brand and login elements
    expect(find.text('ENGLISH ACADEMY'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('New Student'), findsOneWidget);
  });

  test('KidsUnitsCatalog divides Levels 1-5 into 8 contiguous curriculum units', () {
    for (int lvl = 1; lvl <= 5; lvl++) {
      final units = KidsUnitsCatalog.getUnitsForLevel(lvl);
      expect(units.length, 8, reason: 'Level $lvl must contain 8 units');
      for (int i = 0; i < 8; i++) {
        expect(units[i].unitNumber, i + 1);
        expect(units[i].listenEnd > units[i].listenStart, true);
        expect(units[i].readEnd > units[i].readStart, true);
        expect(units[i].traceEnd > units[i].traceStart, true);
        expect(units[i].speakingWords.isNotEmpty, true);
        if (i > 0) {
          expect(units[i].listenStart, units[i - 1].listenEnd);
          expect(units[i].readStart, units[i - 1].readEnd);
        }
      }
      if (lvl == 1) {
        // Level 1 must span all 26 letters and all 47 reading exercises without omission
        expect(units.first.listenStart, 0);
        expect(units.last.listenEnd, 26);
        expect(units.first.traceStart, 0);
        expect(units.last.traceEnd, 26);
        expect(units.first.readStart, 0);
        expect(units.last.readEnd, 47);
      } else {
        expect(units.last.listenEnd, 24);
        expect(units.last.readEnd, 24);
      }
    }
  });

  test('KidsStateManager provides Trixie/Leo/Bloop default names and explorer persistence', () async {
    final mgr = KidsStateManager.instance;
    expect(mgr.getBuddyName('fox'), 'Trixie');
    expect(mgr.getBuddyName('lion'), 'Leo');
    expect(mgr.getBuddyName('monster'), 'Bloop');

    await mgr.saveExplorerSetup(
      buddyId: 'monster',
      outfits: const {
        'hat': 'wizard',
        'glasses': 'cool',
        'cape': 'hero',
        'boots': 'rainbow_boots',
        'badge': 'star',
      },
      coins: 300,
      buddyNames: const {'monster': 'Coco'},
    );
    expect(mgr.getSelectedBuddy(), 'monster');
    expect(mgr.getBuddyName('monster'), 'Coco');
    expect(mgr.getExplorerCoins(), 300);
    expect(mgr.getEquippedOutfits()['hat'], 'wizard');
    expect(mgr.getEquippedOutfits()['boots'], 'rainbow_boots');
  });

  testWidgets('PinMorphingBox & LetterTracingSketchScreen fit compact 320px width without overflow', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 560);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: PinMorphingBox(
                  pinLength: 6,
                  currentPin: '12',
                  verdict: PinVerdict.idle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(PinMorphingBox), findsOneWidget);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: LetterTracingSketchScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('DONE'), findsOneWidget);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: ActiveExplorerAvatar(),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(ActiveExplorerAvatar), findsOneWidget);
    expect(find.text('Coco'), findsOneWidget);
  });
}
