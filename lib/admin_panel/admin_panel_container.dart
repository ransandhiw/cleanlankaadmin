import 'package:flutter/material.dart';
import 'package:clean_lanka_admin/admin_panel/admin_scaffold.dart';
import 'package:clean_lanka_admin/admin_panel/dashboard_screen.dart';
import 'package:clean_lanka_admin/admin_panel/schedules_page.dart';
import 'package:clean_lanka_admin/admin_panel/notices_page.dart'; // Import the actual NoticesPage
//import 'package:clean_lanka_admin/admin_panel/placeholder_screen.dart'; // Keep this for other placeholder screens
import 'package:clean_lanka_admin/admin_panel/pickup_point_suggestions_page.dart'; // Correct import for the new page


class AdminPanelContainer extends StatefulWidget {
  const AdminPanelContainer({super.key});

  @override
  State<AdminPanelContainer> createState() => _AdminPanelContainerState();
}

class _AdminPanelContainerState extends State<AdminPanelContainer> {
  String _currentRoute = '/dashboard'; // Default route for the admin panel

  // Map routes to their respective widgets
  final Map<String, Widget> _screenMap = {
    '/dashboard': const DashboardScreen(),
    '/schedules': const ManageSchedulesScreen(),
    '/notices': NoticesPage(),
    '/user_suggestions': const PickupPointSuggestionsPage(), // Ensure const is used if possible, or removed if stateful
    
  };

  void _onSidebarItemTap(String route) {
    setState(() {
      _currentRoute = route;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Determine the title based on the current route for the AppBar
    String displayTitle = _currentRoute
        .replaceAll('/', '') // Remove leading slash
        .replaceAll('_', ' ') // Replace underscores with spaces
        .split(' ') // Split by space
        .map((word) => word.isNotEmpty ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}' : '') // Capitalize each word
        .join(' '); // Join back with spaces

    if (displayTitle.isEmpty) {
      displayTitle = 'Admin Panel'; // Fallback title
    }

    return AdminScaffold(
      title: displayTitle, // Dynamic title for the AppBar
      currentRoute: _currentRoute,
      body: _screenMap[_currentRoute] ?? const Center(child: Text('Page Not Found')), // Display the selected screen
      onSidebarItemTap: _onSidebarItemTap, // Pass the callback to AdminScaffold
    );
  }
}