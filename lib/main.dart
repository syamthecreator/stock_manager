import 'package:material_ui/material_ui.dart';
import 'package:stock_manager/app/app.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String _supabaseUrl = 'https://gijfnqtxvtvjuddisosu.supabase.co';
const String _supabasePublishableKey =
    'sb_publishable_FgCB558lHgvy5fKBwljzxA_bmOjB8MO';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: _supabaseUrl,
    publishableKey: _supabasePublishableKey,
  );
  runApp(const StockApp());
}
