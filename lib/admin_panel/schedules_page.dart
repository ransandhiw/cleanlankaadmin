import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// Removed: import 'package:clean_lanka_admin/admin_panel/admin_scaffold.dart'; // No longer needed here

class ManageSchedulesScreen extends StatefulWidget {
  const ManageSchedulesScreen({super.key});

  @override
  State<ManageSchedulesScreen> createState() => _ManageSchedulesScreenState();
}

class _ManageSchedulesScreenState extends State<ManageSchedulesScreen> {
  List<Map<String, dynamic>> schedules = []; // Use Map<String, dynamic> for better type safety
  bool isLoading = true; // Added loading state

  @override
  void initState() {
    super.initState();
    fetchSchedules();
  }

  Future<void> fetchSchedules() async {
    setState(() {
      isLoading = true; // Set loading to true before fetching
    });
    try {
      final response = await Supabase.instance.client
          .from('waste_schedules')
          .select()
          .order('collection_day', ascending: true);

      if (mounted) {
        setState(() {
          schedules = List<Map<String, dynamic>>.from(response); // Ensure correct type
          isLoading = false; // Data loaded
        });
      }
    } catch (e) {
      debugPrint('Error fetching schedules: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load schedules: $e'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          isLoading = false; // Stop loading even on error
        });
      }
    }
  }

  Future<void> deleteSchedule(String id) async {
    try {
      await Supabase.instance.client
          .from('waste_schedules')
          .delete()
          .eq('id', id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Schedule deleted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
      fetchSchedules(); // Refresh the list after deletion
    } catch (e) {
      debugPrint('Error deleting schedule: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete schedule: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Function to show a confirmation dialog for deletion
  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: const Text('Are you sure you want to delete this schedule?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                if (!context.mounted) return; // Guard against context use
                Navigator.of(context).pop(); // Dismiss dialog
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!context.mounted) return; // Guard against context use
                Navigator.of(context).pop(); // Dismiss dialog
                deleteSchedule(id); // Proceed with deletion
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // Dialog for adding a new schedule
  Future<void> _showAddScheduleDialog() async {
    final areaCtrl = TextEditingController();
    final dayCtrl = TextEditingController();
    final timeCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>(); // Renamed from _formKey

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add New Schedule'),
          content: Form(
            key: formKey, // Using renamed key
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: areaCtrl,
                    decoration: const InputDecoration(labelText: 'Area'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter an area';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: dayCtrl,
                    decoration: const InputDecoration(labelText: 'Collection Day (e.g., Monday, Tuesday)'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a collection day';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: timeCtrl,
                    decoration: const InputDecoration(labelText: 'Collection Time (e.g., 8:00 AM - 12:00 PM)'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a collection time';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                if (!context.mounted) return; // Guard against context use
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) { // Using renamed key
                  try {
                    await Supabase.instance.client.from('waste_schedules').insert({
                      'area': areaCtrl.text.trim(),
                      'collection_day': dayCtrl.text.trim(),
                      'collection_time': timeCtrl.text.trim(),
                    });
                    if (!context.mounted) return; // Guard against context use
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Schedule added successfully!'), backgroundColor: Colors.green),
                    );
                    if (!context.mounted) return; // Guard against context use
                    Navigator.of(context).pop(); // Dismiss dialog
                    fetchSchedules(); // Refresh list
                  } catch (e) {
                    debugPrint('Error adding schedule: $e');
                    if (!context.mounted) return; // Guard against context use
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to add schedule: $e'), backgroundColor: Colors.red),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Add Schedule', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // Dialog for editing an existing schedule
  Future<void> _showEditScheduleDialog(Map<String, dynamic> schedule) async {
    final areaCtrl = TextEditingController(text: schedule['area']?.toString() ?? '');
    final dayCtrl = TextEditingController(text: schedule['collection_day']?.toString() ?? '');
    final timeCtrl = TextEditingController(text: schedule['collection_time']?.toString() ?? '');
    final formKey = GlobalKey<FormState>(); // Renamed from _formKey

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Edit Schedule'),
          content: Form(
            key: formKey, // Using renamed key
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: areaCtrl,
                    decoration: const InputDecoration(labelText: 'Area'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter an area';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: dayCtrl,
                    decoration: const InputDecoration(labelText: 'Collection Day (e.g., Monday, Tuesday)'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a collection day';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: timeCtrl,
                    decoration: const InputDecoration(labelText: 'Collection Time (e.g., 8:00 AM - 12:00 PM)'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a collection time';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                if (!context.mounted) return; // Guard against context use
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) { // Using renamed key
                  try {
                    await Supabase.instance.client.from('waste_schedules').update({
                      'area': areaCtrl.text.trim(),
                      'collection_day': dayCtrl.text.trim(),
                      'collection_time': timeCtrl.text.trim(),
                    }).eq('id', schedule['id']); // Update based on ID
                    if (!context.mounted) return; // Guard against context use
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Schedule updated successfully!'), backgroundColor: Colors.green),
                    );
                    if (!context.mounted) return; // Guard against context use
                    Navigator.of(context).pop(); // Dismiss dialog
                    fetchSchedules(); // Refresh list
                  } catch (e) {
                    debugPrint('Error updating schedule: $e');
                    if (!context.mounted) return; // Guard against context use
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to update schedule: $e'), backgroundColor: Colors.red),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue), // Blue for update
              child: const Text('Update Schedule', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // The constant part of the width calculation
    const double sidebarAndPaddingWidth = 280.0 + (2.0 * 32.0); // 280 (sidebar) + 64 (left/right padding)

    // This screen no longer returns AdminScaffold. It returns its body content.
    return Stack( // Use Stack to position the FloatingActionButton within this screen's body
      children: [
        Positioned.fill( // Ensure the content fills the available space
          child: Padding(
            padding: const EdgeInsets.all(32.0), // Consistent padding
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Waste Collection Schedules',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade800, // Secondary color for title
                      ),
                ),
                const SizedBox(height: 24),
                Expanded( // Allows the table to take available space
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : schedules.isEmpty
                          ? Center(
                              child: Text(
                                'No schedules found.',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey),
                              ),
                            )
                          : Card( // Wrap DataTable in a Card for better styling
                              elevation: 6,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              child: SingleChildScrollView( // For horizontal scrolling if table is wide
                                scrollDirection: Axis.horizontal,
                                child: ConstrainedBox( // Ensure minimum width for the table
                                  constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - sidebarAndPaddingWidth), // Use simplified calculation directly
                                  child: DataTable(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: Colors.grey.shade300, width: 1),
                                    ),
                                    headingRowColor: WidgetStateProperty.resolveWith<Color?>(
                                      (Set<WidgetState> states) {
                                        return Colors.green.shade100; // Light green for heading
                                      },
                                    ),
                                    dataRowColor: WidgetStateProperty.resolveWith<Color?>(
                                      (Set<WidgetState> states) {
                                        return Colors.white; // White for data rows
                                      },
                                    ),
                                    columnSpacing: 40, // Increased spacing between columns
                                    horizontalMargin: 20, // Margin for the table
                                    columns: const [
                                      DataColumn(label: Text('Area', style: TextStyle(fontWeight: FontWeight.bold))),
                                      DataColumn(label: Text('Collection Day', style: TextStyle(fontWeight: FontWeight.bold))),
                                      DataColumn(label: Text('Time', style: TextStyle(fontWeight: FontWeight.bold))),
                                      DataColumn(label: Text('Edit', style: TextStyle(fontWeight: FontWeight.bold))),
                                      DataColumn(label: Text('Delete', style: TextStyle(fontWeight: FontWeight.bold))),
                                    ],
                                    rows: schedules.map((schedule) {
                                      return DataRow(cells: [
                                        DataCell(Text(schedule['area']?.toString() ?? 'N/A')),
                                        DataCell(Text(schedule['collection_day']?.toString() ?? 'N/A')),
                                        DataCell(Text(schedule['collection_time']?.toString() ?? 'N/A')),
                                        DataCell(
                                          IconButton(
                                            icon: const Icon(Icons.edit, color: Colors.blue), // Secondary color for edit
                                            onPressed: () {
                                              _showEditScheduleDialog(schedule); // Call edit dialog
                                            },
                                          ),
                                        ),
                                        DataCell(
                                          IconButton(
                                            icon: const Icon(Icons.delete, color: Colors.red),
                                            onPressed: () => _confirmDelete(schedule['id'].toString()), // Show confirmation
                                          ),
                                        ),
                                      ]);
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ),
                        ),
                
              ],
            ),
          ),
        ),
        Positioned( // Position the FloatingActionButton
          bottom: 32.0, // Adjust as needed for padding from bottom
          right: 32.0, // Adjust as needed for padding from right
          child: FloatingActionButton(
            onPressed: () {
              _showAddScheduleDialog(); // Call add schedule dialog
            },
            backgroundColor: const Color(0xFF4CAF50), // Primary green color
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ],
    );
  }
}