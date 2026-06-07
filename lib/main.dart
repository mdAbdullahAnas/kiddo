import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme/app_theme.dart';
import 'data/models/progress_model.dart';
import 'routes/app_router.dart';
import 'core/constants/app_constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  
  // Register Adapters
  Hive.registerAdapter(ProgressModelAdapter());
  
  // Open Boxes
  await Hive.openBox<ProgressModel>(AppConstants.userProgressBox);
  await Hive.openBox<int>(AppConstants.settingsBox);

  runApp(
    const ProviderScope(
      child: KiddoLearnApp(),
    ),
  );
}

class KiddoLearnApp extends StatelessWidget {
  const KiddoLearnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light, // Defaulting to light for kids
      routerConfig: goRouter,
    );
  }
}
