import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:italir_pothe/features/play_learn/controllers/play_learn_controller.dart';
import 'package:italir_pothe/features/play_learn/models/play_learn_models.dart';
import 'package:italir_pothe/features/play_learn/views/play_learn_map_view.dart';
import 'package:italir_pothe/features/play_learn/views/play_learn_milestone_view.dart';
import 'package:italir_pothe/features/play_learn/views/play_learn_session_view.dart';
import 'package:italir_pothe/features/play_learn/views/play_learn_summary_view.dart';

Widget _wrap(Widget child) => ScreenUtilInit(
  designSize: const Size(390, 884),
  builder: (_, _) => GetMaterialApp(home: child),
);

void main() {
  final List<String> errs = <String>[];
  setUp(() {
    errs.clear();
    FlutterError.onError = (FlutterErrorDetails d) {
      FlutterError.dumpErrorToConsole(d, forceReport: true);
      errs.add(d.exceptionAsString().split('\n').first);
    };
    Get.reset();
    Get.testMode = true;
    Get.put(PlayLearnController());
  });

  Future<void> sized(WidgetTester t) async {
    t.view.physicalSize = const Size(390 * 3, 884 * 3);
    t.view.devicePixelRatio = 3;
  }

  testWidgets('map renders', (WidgetTester t) async {
    await sized(t);
    await t.pumpWidget(_wrap(const PlayLearnMapView()));
    await t.pump(const Duration(milliseconds: 500));
    expect(errs, isEmpty);
  });

  testWidgets('milestone renders', (WidgetTester t) async {
    await sized(t);
    await t.pumpWidget(_wrap(const PlayLearnMilestoneView()));
    await t.pump(const Duration(milliseconds: 500));
    expect(errs, isEmpty);
  });

  for (final PlSkill skill in PlSkill.values) {
    testWidgets('every ${skill.name} challenge renders + summary', (
      WidgetTester t,
    ) async {
      await sized(t);
      final PlayLearnController c = Get.find<PlayLearnController>();
      c.startSkill(skill);
      await t.pumpWidget(_wrap(const PlayLearnSessionView()));
      for (int i = 0; i < c.sessionChallenges.length; i++) {
        await t.pump(const Duration(milliseconds: 400));
        expect(errs, isEmpty, reason: c.current.id);
        c.setAnswer(complete: true, correct: i.isEven);
        c.check();
        await t.pump(const Duration(milliseconds: 400));
        expect(errs, isEmpty, reason: '${c.current.id} (locked)');
        if (i < c.sessionChallenges.length - 1) c.continueNext();
      }
      await t.pumpWidget(_wrap(const PlayLearnSummaryView()));
      await t.pump(const Duration(milliseconds: 400));
      expect(errs, isEmpty);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 30));
    });
  }
}
