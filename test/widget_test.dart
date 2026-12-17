import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:finance_tracker/main.dart';
import 'package:finance_tracker/controllers/transaction_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    const channel = MethodChannel('plugins.flutter.io/path_provider');

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      channel,
          (MethodCall methodCall) async {
        final directory = await Directory.systemTemp.createTemp();
        return directory.path;
      },
    );

    await GetStorage.init();
    Get.put(TransactionController());
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Finance Tracker app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const FinanceTrackerApp());

    expect(find.text('Finance Tracker'), findsOneWidget);
    expect(find.text('Available Balance'), findsOneWidget);
  });
}