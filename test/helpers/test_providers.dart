import 'package:duka/providers/app_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory SharedPreferences backed by [values].
Future<SharedPreferences> mockPrefs([
  Map<String, Object> values = const {},
]) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

/// Fully initialised providers with no network delay and no demo seeding.
Future<List<SingleChildWidget>> testProviders() async {
  final prefs = await mockPrefs();
  return AppProviders.create(
    prefs,
    catalogDelay: Duration.zero,
    waitForCatalog: true,
    seedDemoData: false,
  );
}
