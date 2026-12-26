import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:italir_pothe/features/cils_exam/controllers/cils_exam_controller.dart';
import 'package:italir_pothe/features/cils_exam/views/cils_center_view.dart';
import 'package:italir_pothe/features/cils_exam/views/cils_history_view.dart';
import 'package:italir_pothe/features/cils_exam/views/cils_packages_view.dart';
import 'package:italir_pothe/features/cils_exam/views/cils_prep_view.dart';
import 'package:italir_pothe/features/cils_exam/views/cils_results_view.dart';
import 'package:italir_pothe/features/cils_exam/views/cils_runner_view.dart';
import 'package:italir_pothe/features/cils_exam/views/widgets/cils_common.dart';

Widget _wrap(Widget child) => ScreenUtilInit(
  designSize: const Size(390, 884),
  builder: (_, _) => GetMaterialApp(home: child),
);

void main() {
  final List<String> errs = <String>[];
  late CilsExamController c;

  setUp(() {
    errs.clear();
    FlutterError.onError = (FlutterErrorDetails d) {
      FlutterError.dumpErrorToConsole(d, forceReport: true);
      errs.add(d.exceptionAsString().split('\n').first);
    };
    Get.reset();
    Get.testMode = true;
    c = Get.put(CilsExamController());
  });

  Future<void> render(WidgetTester t, Widget w) async {
    t.view.physicalSize = const Size(390 * 3, 884 * 3);
    t.view.devicePixelRatio = 3;
    await t.pumpWidget(_wrap(w));
    await t.pump(const Duration(milliseconds: 400));
  }

  Future<void> settle(WidgetTester t) =>
      t.pump(const Duration(milliseconds: 400));

  testWidgets('prep + centre render in free, limit and pro', (
    WidgetTester t,
  ) async {
    for (final CilsTier tier in CilsTier.values) {
      c.tier.value = tier;
      c.freeUsed.value = tier == CilsTier.limitReached ? 3 : 1;
      await render(t, const CilsPrepView());
      await render(t, const CilsCenterView());
      c.fullSimulation.value = false;
      await settle(t);
      c.fullSimulation.value = true;
      expect(errs, isEmpty, reason: tier.name);
    }
  });

  testWidgets('history, packages, checkout render', (WidgetTester t) async {
    await render(t, const CilsHistoryView());
    for (final int n in <int>[1, 5, 50]) {
      c.setCredits(n);
      await render(t, const CilsPackagesView());
    }
    for (int m = 0; m < 3; m++) {
      c.payMethod.value = m;
      await render(t, const CilsCheckoutView());
    }
    expect(errs, isEmpty);
  });

  testWidgets('popups render (upgrade, tips EN/BN, briefing)', (
    WidgetTester t,
  ) async {
    await render(t, const CilsPrepView());
    showCilsUpgradePopup();
    await settle(t);
    Get.back<void>();
    await settle(t);
    for (final bool bn in <bool>[false, true]) {
      c.bengali.value = bn;
      showCilsTips();
      await settle(t);
      for (int s = 0; s < 3; s++) {
        c.tipsStep.value = s;
        await settle(t);
      }
      Get.back<void>();
      await settle(t);
      showCilsBriefing();
      await settle(t);
      Get.back<void>();
      await settle(t);
    }
    expect(errs, isEmpty);
  });

  testWidgets('every runner part and checkpoint renders', (
    WidgetTester t,
  ) async {
    await render(t, const CilsRunnerView());
    for (int s = 0; s < 4; s++) {
      for (int p = 0; p < 2; p++) {
        c.section.value = s;
        c.part.value = p;
        await settle(t);
        expect(errs, isEmpty, reason: 'section $s part $p');
      }
      if (s < 3) {
        c.section.value = s;
        showCilsCheckpoint();
        await settle(t);
        Get.back<void>();
        await settle(t);
        expect(errs, isEmpty, reason: 'checkpoint after $s');
      }
    }
    // Oral: chosen situation + started dialogue, chosen topic.
    c.section.value = 3;
    c.part.value = 0;
    c.situation.value = 1;
    await settle(t);
    c.dialogStarted.value = true;
    await settle(t);
    c.part.value = 1;
    c.topic.value = 0;
    await settle(t);
    // Reading cloze interactions.
    c.section.value = 1;
    c.part.value = 0;
    c.fillGap('gratuito');
    c.clearGap(1);
    await settle(t);
    expect(errs, isEmpty);
  });

  testWidgets('writing compact mode renders', (WidgetTester t) async {
    c.section.value = 2;
    await render(t, const CilsRunnerView());
    await t.tap(find.byType(TextField));
    await settle(t);
    c.part.value = 1;
    await settle(t);
    await t.tap(find.byType(TextField));
    await settle(t);
    expect(errs, isEmpty);
  });

  testWidgets('results render pending, passed, failed (expanded)', (
    WidgetTester t,
  ) async {
    await render(t, const CilsResultsView());
    for (int i = 0; i < 3; i++) {
      c.cycleResults();
      c.expanded.addAll(<int>{0, 1, 2, 3});
      await settle(t);
      expect(errs, isEmpty, reason: c.resultState.value.name);
    }
  });
}
