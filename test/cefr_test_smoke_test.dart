import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:italir_pothe/features/cefr_test/controllers/cefr_test_controller.dart';
import 'package:italir_pothe/features/cefr_test/models/cefr_models.dart';
import 'package:italir_pothe/features/cefr_test/views/cefr_checkout_view.dart';
import 'package:italir_pothe/features/cefr_test/views/cefr_detailed_results_view.dart';
import 'package:italir_pothe/features/cefr_test/views/cefr_home_view.dart';
import 'package:italir_pothe/features/cefr_test/views/cefr_packages_view.dart';
import 'package:italir_pothe/features/cefr_test/views/cefr_question_view.dart';
import 'package:italir_pothe/features/cefr_test/views/cefr_results_view.dart';
import 'package:italir_pothe/features/cefr_test/views/cefr_speaking_view.dart';
import 'package:italir_pothe/features/cefr_test/views/cefr_test_intro_view.dart';

Widget _wrap(Widget child) => ScreenUtilInit(
  designSize: const Size(390, 884),
  builder: (_, _) => GetMaterialApp(home: child),
);

void main() {
  final List<String> errs = <String>[];
  late CefrTestController c;

  setUp(() {
    errs.clear();
    FlutterError.onError = (FlutterErrorDetails d) {
      FlutterError.dumpErrorToConsole(d, forceReport: true);
      errs.add(d.exceptionAsString().split('\n').first);
    };
    Get.reset();
    Get.testMode = true;
    c = Get.put(CefrTestController());
  });

  Future<void> render(WidgetTester t, Widget w) async {
    t.view.physicalSize = const Size(390 * 3, 884 * 3);
    t.view.devicePixelRatio = 3;
    await t.pumpWidget(_wrap(w));
    await t.pump(const Duration(milliseconds: 400));
  }

  testWidgets('home renders (trial + limit reached)', (WidgetTester t) async {
    await render(t, const CefrHomeView());
    c.toggleTrialDemo();
    await t.pump(const Duration(milliseconds: 300));
    expect(errs, isEmpty);
  });

  for (final CefrBilling b in CefrBilling.values) {
    testWidgets('packages + checkout render (${b.name})', (
      WidgetTester t,
    ) async {
      c.setBilling(b);
      await render(t, const CefrPackagesView());
      await render(t, const CefrCheckoutView());
      expect(errs, isEmpty);
    });
  }

  testWidgets('intro, speaking, results render', (WidgetTester t) async {
    await render(t, const CefrTestIntroView());
    await render(t, const CefrSpeakingView());
    await render(t, const CefrResultsView());
    await render(t, const CefrDetailedResultsView());
    await t.pumpWidget(const SizedBox());
    expect(errs, isEmpty);
  });

  testWidgets('all 30 questions render', (WidgetTester t) async {
    await render(t, const CefrQuestionView());
    for (int i = 0; i < c.questions.length; i++) {
      c.questionIndex.value = i;
      await t.pump(const Duration(milliseconds: 300));
      expect(errs, isEmpty, reason: 'question ${i + 1}');
    }
  });
}
