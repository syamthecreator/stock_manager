import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:stock_manager/core/provider/stock_manager_provider.dart';
import 'package:stock_manager/core/provider/theme_provider.dart';
import 'package:stock_manager/core/theme/app_colors.dart';
import 'package:stock_manager/features/overview/presentation/screens/home_screen.dart';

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
          title: 'Wholesale Stock Manager',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,
          themeAnimationDuration: const Duration(milliseconds: 360),
          themeAnimationCurve: Curves.easeInOutCubic,
          theme: ThemeData(
            brightness: Brightness.light,
            useMaterial3: true,
            scaffoldBackgroundColor: AppColors.light.pageBg,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.light.primary,
              brightness: Brightness.light,
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            useMaterial3: true,
            scaffoldBackgroundColor: AppColors.dark.pageBg,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.dark.primary,
              brightness: Brightness.dark,
            ),
          ),
          home: const WholesaleHomeScreen(),
        ),
      ),
    );
  }
}
