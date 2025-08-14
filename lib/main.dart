import 'package:estudo_mvp/services/notification_service.dart';
import 'package:estudo_mvp/services/storage_service.dart';
import 'package:estudo_mvp/state/study_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/register_page.dart';
import 'screens/timeline_page.dart';
import 'screens/summary_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ensureTimeZoneInit();
  final notificationService = NotificationService();
  await notificationService.init();
  await notificationService.requestPermissions();

  final storage = StorageService();

  runApp(ProviderScope(
    overrides: [
      storageServiceProvider.overrideWithValue(storage),
      notificationServiceProvider.overrideWithValue(notificationService),
    ],
    child: const MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Estudos',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const HomeTabs(),
    );
  }
}

class HomeTabs extends StatefulWidget {
  const HomeTabs({super.key});

  @override
  State<HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<HomeTabs> {
  int _index = 0;
  final _pages = const [RegisterPage(), TimelinePage(), SummaryPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _pages[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.add_circle_outline), label: 'Registrar'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Histórico'),
          NavigationDestination(icon: Icon(Icons.assessment), label: 'Resumo'),
        ],
        onDestinationSelected: (i) => setState(() => _index = i),
      ),
    );
  }
}
