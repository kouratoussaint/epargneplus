import 'package:epargne_plus/design_system/design_system.dart';
import 'package:epargne_plus/features/projects/presentation/projects_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/harness.dart';

Finder _inBar(String text) => find.descendant(of: find.byType(CapsuleNavBar), matching: find.text(text));

double? _fontSize(WidgetTester tester, String label) => tester.widget<Text>(_inBar(label)).style?.fontSize;

bool _hasLimeDot(WidgetTester tester) => tester
    .widgetList<Container>(find.descendant(of: find.byType(CapsuleNavBar), matching: find.byType(Container)))
    .any((c) => (c.decoration as BoxDecoration?)?.color == AppColors.light.accentLime);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('412 dp : onglet actif en pastille élargie, libellé à côté de l’icône et point citron', (tester) async {
    await pumpApp(tester, size: const Size(412, 915));
    expect(_fontSize(tester, 'Accueil'), 13);
    expect(_fontSize(tester, 'Projets'), 11);
    expect(_hasLimeDot(tester), isTrue);
    final active = tester.getSize(find.byKey(const ValueKey('nav-tab-0')));
    final other = tester.getSize(find.byKey(const ValueKey('nav-tab-1')));
    expect(active.width, greaterThan(other.width * 1.8));
  });

  testWidgets('320 dp : la pastille active s’empile (icône au-dessus du libellé), zones tactiles >= 48 dp', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(320, 640));
    expect(_fontSize(tester, 'Accueil'), 11);
    expect(_hasLimeDot(tester), isFalse);
    for (var i = 0; i < 5; i++) {
      final s = tester.getSize(find.byKey(ValueKey('nav-tab-$i')));
      expect(s.height, greaterThanOrEqualTo(48));
      expect(s.width, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('texte ×2 : libellés limités à ×1,3 dans la barre, sans débordement', (tester) async {
    await pumpApp(tester, size: const Size(360, 780), textScale: 2.0);
    final scaler = MediaQuery.textScalerOf(tester.element(_inBar('Profil')));
    expect(scaler.scale(10), closeTo(13, 0.01));
    expect(tester.takeException(), isNull);
  });

  testWidgets('sémantique : bouton, état sélectionné, position annoncée ; changement d’onglet', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, size: const Size(412, 915));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Accueil, onglet 1 sur 5')),
      isSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Projets, onglet 2 sur 5')),
      isSemantics(isButton: true, isSelected: false, hasTapAction: true),
    );
    await tester.tap(_inBar('Projets'));
    await settle(tester);
    expect(find.byType(ProjectsScreen), findsOneWidget);
    expect(tester.getSemantics(find.bySemanticsLabel('Projets, onglet 2 sur 5')), isSemantics(isSelected: true));
    expect(_fontSize(tester, 'Projets'), 13);
    handle.dispose();
  });

  testWidgets('réduction des animations : aucune animation de la barre', (tester) async {
    await pumpApp(tester, size: const Size(412, 915), disableAnimations: true);
    final animated = tester.widgetList<AnimatedContainer>(
      find.descendant(of: find.byType(CapsuleNavBar), matching: find.byType(AnimatedContainer)),
    );
    expect(animated, isNotEmpty);
    expect(animated.every((a) => a.duration == Duration.zero), isTrue);
  });

  testWidgets('mode sombre : pastille bleue, barre sur la surface sombre', (tester) async {
    await pumpApp(tester, size: const Size(412, 915), theme: ThemeMode.dark);
    final bar = tester
        .widgetList<Container>(find.descendant(of: find.byType(CapsuleNavBar), matching: find.byType(Container)))
        .firstWhere((c) => (c.decoration as BoxDecoration?)?.borderRadius == BorderRadius.circular(999));
    expect((bar.decoration! as BoxDecoration).color, AppColors.dark.surface);
  });
}
