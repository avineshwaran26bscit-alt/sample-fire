import 'package:flutter/material.dart';
import 'app.dart';
import 'state/app_state_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppStateController();
  await controller.init();
  runApp(FirewiseApp(controller: controller));
}
