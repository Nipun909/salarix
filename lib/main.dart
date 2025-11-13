import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';

// Global ScaffoldMessenger key (optional but kept since it's frontend)
final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
GlobalKey<ScaffoldMessengerState>();

final RouteObserver<ModalRoute<void>> routeObserver =
RouteObserver<ModalRoute<void>>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My App',
      navigatorObservers: [routeObserver],

      // Global ScaffoldMessenger key
      scaffoldMessengerKey: rootScaffoldMessengerKey,

      home: DashboardScreen(userName: 'Nipun'),
    );
  }
}
