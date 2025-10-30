import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:clean_lanka_admin/admin_panel/login_screen.dart'; // Ensure this is imported for logout navigation

class AdminScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final String currentRoute;
  final ValueChanged<String> onSidebarItemTap; // This is the crucial parameter

  const AdminScaffold({
    super.key,
    required this.title,
    required this.body,
    required this.currentRoute,
    required this.onSidebarItemTap, // It must be required in the constructor
  });

  // Helper widget for navigation items
  Widget _buildSidebarItem(BuildContext context, IconData icon, String label, String route) {
    final isSelected = route == currentRoute;
    return ListTile(
      leading: Icon(icon, color: isSelected ? Colors.white : Colors.white70),
      tileColor: isSelected ? Colors.green[700] : null,
      title: Text(
        label,
        style: TextStyle(color: isSelected ? Colors.white : Colors.white70),
      ),
      onTap: () {
        // Use the callback to notify the parent (AdminPanelContainer) to change the displayed screen
        onSidebarItemTap(route);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // LEFT SIDEBAR
          Container(
            width: 250,
            color: const Color(0xFF4CAF50), // Your primary green color
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DrawerHeader(
                  margin: EdgeInsets.only(bottom: 8.0), // Adjust margin for spacing
                  child: Align( // Align text to center
                    alignment: Alignment.center,
                    child: Text(
                      'Admin Panel',
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const Divider(color: Colors.white54, height: 1), // Separator below header
                _buildSidebarItem(context, Icons.dashboard, 'Dashboard', '/dashboard'),
                _buildSidebarItem(context, Icons.calendar_month, 'Waste Schedules', '/schedules'),
                _buildSidebarItem(context, Icons.announcement, 'Notices', '/notices'),
                _buildSidebarItem(context, Icons.how_to_vote, 'Suggestions', '/user_suggestions'),
                _buildSidebarItem(context, Icons.notifications, 'Push Notifications', '/push_notifications'),
                const Spacer(), // Pushes logout to the bottom
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.white),
                  title: const Text('Logout', style: TextStyle(color: Colors.white)),
                  onTap: () async {
                    await Supabase.instance.client.auth.signOut();
                    if (context.mounted) {
                      // Navigate back to login screen, replacing the entire navigation stack
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const AdminLoginScreen()),
                        (Route<dynamic> route) => false, // Remove all previous routes
                      );
                    }
                  },
                ),
                const SizedBox(height: 16), // Padding at the bottom
              ],
            ),
          ),

          // MAIN CONTENT AREA
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppBar(
                  title: Text(title, style: const TextStyle(color: Colors.white)),
                  backgroundColor: const Color(0xFF4CAF50), // Your primary green color
                  elevation: 0,
                  // We explicitly set automaticallyImplyLeading to false because AdminScaffold
                  // manages its own navigation structure and doesn't use the default back button.
                  automaticallyImplyLeading: false,
                ),
                Expanded(child: body), // The dynamic content body
              ],
            ),
          ),
        ],
      ),
    );
  }
}