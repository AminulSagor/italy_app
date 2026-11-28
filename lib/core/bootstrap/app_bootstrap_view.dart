import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_bootstrap_controller.dart';

class AppBootstrapView extends GetView<AppBootstrapController> {
  const AppBootstrapView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Starting…'),
          ],
        ),
      ),
    );
  }
}
