import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';

// Type registrations
import 'features/medications/data/models/medication_model.dart';
import 'features/medications/data/models/medication_log_model.dart';
import 'features/medications/data/models/patient_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Offline Hive DB Storage
  await Hive.initFlutter();
  
  // Register manual custom adapters
  Hive.registerAdapter(MedicationAdapter());
  Hive.registerAdapter(MedicationLogAdapter());
  Hive.registerAdapter(PatientProfileAdapter());
  
  // Open sample boxes to demonstrate lazy cache loading in Phase 2
  await Hive.openBox('settings');
  await Hive.openBox<Medication>('medications_box');
  await Hive.openBox<MedicationLog>('logs_box');
  await Hive.openBox<PatientProfile>('patients_box');

  runApp(
    const ProviderScope(
      child: MediCareConnectApp(),
    ),
  );
}

class MediCareConnectApp extends ConsumerWidget {
  const MediCareConnectApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterWithShellProvider);

    return MaterialApp.router(
      title: 'MediCare Connect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light, // Default to clean High-Contrast light theme
      routerConfig: router,
    );
  }
}
