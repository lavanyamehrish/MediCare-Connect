import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Import local page placeholders
import '../../features/medications/presentation/screens/dashboard_screen.dart';
import '../../features/medications/presentation/screens/inventory_screen.dart';
import '../../features/medications/presentation/screens/shopping_list_screen.dart';
import '../../features/medications/presentation/screens/history_screen.dart';
import '../../features/medications/presentation/screens/add_medication_screen.dart';
import '../../features/medications/presentation/screens/edit_medication_screen.dart';
import '../../features/medications/presentation/screens/medication_details_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

// Riverpod Provider to manage router states and hot updates dynamically
final appRouterWithShellProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/patient/doses',
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return NavigationShellLayout(child: child);
        },
        routes: [
          GoRoute(
            path: '/patient/doses',
            builder: (context, state) => const PatientDosesScreen(),
          ),
          GoRoute(
            path: '/patient/inventory',
            builder: (context, state) => const InventoryScreen(),
            routes: [
              GoRoute(
                path: 'add',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const AddMedicationScreen(),
              ),
              GoRoute(
                path: 'details/:id',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return MedicationDetailsScreen(medicationId: id);
                },
              ),
              GoRoute(
                path: 'edit/:id',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return EditMedicationScreen(medicationId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/patient/shopping',
            builder: (context, state) => const ShoppingListScreen(),
          ),
          GoRoute(
            path: '/patient/history',
            builder: (context, state) => const HistoryScreen(),
          ),
        ],
      ),
    ],
  );
});

// Structural companion container representing the Shell Navigation Layout
class NavigationShellLayout extends StatefulWidget {
  final Widget child;
  const NavigationShellLayout({super.key, required this.child});

  @override
  State<NavigationShellLayout> createState() => _NavigationShellLayoutState();
}

class _NavigationShellLayoutState extends State<NavigationShellLayout> {
  int _currentIndex = 0;

  void _onNavigationItemTapped(BuildContext context, int index) {
    setState(() {
      _currentIndex = index;
    });

    switch (index) {
      case 0:
        context.go('/patient/doses');
        break;
      case 1:
        context.go('/patient/inventory');
        break;
      case 2:
        context.go('/patient/shopping');
        break;
      case 3:
        context.go('/patient/history');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: widget.child),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => _onNavigationItemTapped(context, index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.alarm_on_rounded),
            label: 'My Doses',
          ),
          NavigationDestination(
            icon: Icon(Icons.vaccines_rounded),
            label: 'Inventory',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_rounded),
            label: 'Shopping',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            label: 'History',
          ),
        ],
      ),
    );
  }
}