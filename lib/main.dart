import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wholesale_stock/core/theme/ds_colors.dart';
import 'package:wholesale_stock/features/overview/presentation/screens/wholesale_home_screen.dart';
import 'package:wholesale_stock/core/provider/theme_provider.dart';
import 'package:wholesale_stock/core/provider/wholesale_stock_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WholesaleStockApp());
}

class WholesaleStockApp extends StatelessWidget {
  const WholesaleStockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => WholesaleStockProvider()..init()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) => MaterialApp(
          title: 'Stock Analytics',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,
          themeAnimationDuration: const Duration(milliseconds: 360),
          themeAnimationCurve: Curves.easeInOutCubic,
          theme: ThemeData(
            brightness: Brightness.light,
            useMaterial3: true,
            scaffoldBackgroundColor: DsColors.light.pageBg,
            colorScheme: ColorScheme.fromSeed(
              seedColor: DsColors.light.primary,
              brightness: Brightness.light,
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            useMaterial3: true,
            scaffoldBackgroundColor: DsColors.dark.pageBg,
            colorScheme: ColorScheme.fromSeed(
              seedColor: DsColors.dark.primary,
              brightness: Brightness.dark,
            ),
          ),
          home: const WholesaleHomeScreen(),
        ),
      ),
    );
  }
}
