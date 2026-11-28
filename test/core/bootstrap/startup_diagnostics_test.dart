import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:italir_pothe/core/bootstrap/startup_diagnostics.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('trace returns successful startup stage result', () async {
    final int result = await StartupDiagnostics.trace<int>(
      'test_success',
      () async => 42,
      timeout: const Duration(seconds: 1),
    );

    expect(result, 42);
  });

  test('trace bounds an unresponsive startup stage', () async {
    final Completer<void> neverCompletes = Completer<void>();

    await expectLater(
      StartupDiagnostics.trace<void>(
        'test_timeout',
        () => neverCompletes.future,
        timeout: const Duration(milliseconds: 10),
      ),
      throwsA(isA<TimeoutException>()),
    );
  });
}
