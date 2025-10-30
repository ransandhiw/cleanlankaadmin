import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// Removed: import 'package:clean_lanka_admin/admin_panel/admin_scaffold.dart'; // No longer needed here

class NoticesPage extends StatefulWidget {
  const NoticesPage({super.key});

  @override
  State<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends State<NoticesPage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _rows = [];

  // Controllers for the Add/Edit form on the right panel
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>(); // Form key for the right panel form
  Map<String, dynamic>? _editingNotice; // To hold the notice being edited

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _supabase
          .from('notices')
          .select('notice_id, title, message, posted_at')
          .order('posted_at', ascending: false);

      if (!mounted) return;
      setState(() {
        _rows = List<Map<String, dynamic>>.from(data);
      });
    } on PostgrestException catch (e) {
      _error = 'Failed to load notices: ${e.message}';
      debugPrint('PostgrestException during load: ${e.message}'); // More detailed logging
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${_error!}'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      _error = 'Unexpected error: $e';
      debugPrint('Unexpected error during load: $e'); // More detailed logging
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${_error!}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Function to handle creating or updating a notice
  Future<void> _saveNotice() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true; // Show loading indicator during save
    });

    try {
      final adminId = _supabase.auth.currentUser!.id; // Ensure admin is logged in

      if (_editingNotice == null) {
        // Create new notice
        await _supabase.from('notices').insert({
          'title': _titleController.text.trim(),
          'message': _messageController.text.trim(),
          'posted_by_admin_id': adminId,
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Notice added successfully!'), backgroundColor: Colors.green),
          );
        }
      } else {
        // Update existing notice
        // Ensure notice_id is explicitly cast to String for .eq()
        final String noticeIdToUpdate = _editingNotice!['notice_id'].toString();
        await _supabase
            .from('notices')
            .update({
              'title': _titleController.text.trim(),
              'message': _messageController.text.trim(),
            })
            .eq('notice_id', noticeIdToUpdate); // Use the string ID
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Notice updated successfully!'), backgroundColor: Colors.green),
          );
        }
      }

      _titleController.clear();
      _messageController.clear();
      _editingNotice = null; // Clear editing state
      await _load(); // Reload notices
    } on PostgrestException catch (e) {
      debugPrint('PostgrestException during save: ${e.message}'); // More detailed logging
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: ${e.message}'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint('Unexpected error during save: $e'); // More detailed logging
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unexpected error during save: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Function to set the form for editing
  void _startEditing(Map<String, dynamic> notice) {
    setState(() {
      _editingNotice = notice;
      _titleController.text = notice['title']?.toString() ?? '';
      _messageController.text = notice['message']?.toString() ?? '';
    });
  }

  // Function to clear the form
  void _clearForm() {
    setState(() {
      _editingNotice = null;
      _titleController.clear();
      _messageController.clear();
    });
  }

  // Function to handle deleting a notice
  Future<void> _deleteNotice(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog( // Use dialogContext to avoid lint warning
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this notice?'),
        actions: [
          TextButton(
            onPressed: () {
              if (!dialogContext.mounted) return; // Guard against context use
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!dialogContext.mounted) return; // Guard against context use
              Navigator.pop(dialogContext, true);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() {
      _isLoading = true; // Show loading indicator during delete
    });

    try {
      // Ensure notice_id is explicitly cast to String for .eq()
      await _supabase.from('notices').delete().eq('notice_id', id.toString()); // Use the string ID
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notice deleted successfully!'), backgroundColor: Colors.green),
        );
      }
      await _load(); // Reload notices
    } on PostgrestException catch (e) {
      debugPrint('PostgrestException during delete: ${e.message}'); // More detailed logging
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Delete failed: ${e.message}'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint('Unexpected error during delete: $e'); // More detailed logging
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unexpected error during delete: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // New function to show full notice details in a dialog
  void _showNoticeDetailsDialog(Map<String, dynamic> notice) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        final postedAt = notice['posted_at'] != null
            ? DateTime.parse(notice['posted_at']).toLocal().toString().split(' ')[0]
            : 'N/A';
        return AlertDialog(
          title: Text(notice['title']?.toString() ?? 'Notice Details'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Date: $postedAt', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(notice['message']?.toString() ?? 'No message provided.'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                if (!dialogContext.mounted) return;
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // This screen no longer returns Scaffold. It returns its body content.
    return Padding(
      padding: const EdgeInsets.all(32.0), // Consistent padding
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Column: Notices List/Table
          Expanded(
            flex: 3, // Takes more space
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'All Notices',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade800, // Secondary color for title
                      ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null
                          ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                          : _rows.isEmpty
                              ? Center(
                                  child: Text(
                                    'No notices found.',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey),
                                  ),
                                )
                              : Card(
                                  elevation: 6,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width * 0.5), // Adjust min width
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
                                        columnSpacing: 40,
                                        horizontalMargin: 20,
                                        columns: const [
                                          DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                                          DataColumn(label: Text('Notice', style: TextStyle(fontWeight: FontWeight.bold))),
                                          DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))), // Combined actions
                                        ],
                                        rows: _rows.map((r) {
                                          final postedAt = r['posted_at'] != null
                                              ? DateTime.parse(r['posted_at']).toLocal().toString().split(' ')[0] // Just date
                                              : 'N/A';
                                          return DataRow(
                                            cells: [
                                              DataCell(Text(postedAt)),
                                              DataCell(Text(r['title'] ?? 'N/A')),
                                              DataCell(Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  IconButton(
                                                    icon: const Icon(Icons.info_outline, color: Colors.grey), // Info icon
                                                    tooltip: 'View Details',
                                                    onPressed: () => _showNoticeDetailsDialog(r), // Show details on click
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                                    tooltip: 'Edit Notice',
                                                    onPressed: () => _startEditing(r), // Call edit function
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(Icons.delete, color: Colors.red),
                                                    tooltip: 'Delete Notice',
                                                    onPressed: () => _deleteNotice(r['notice_id'].toString()), // Ensure ID is string
                                                  ),
                                                ],
                                              )),
                                            ],
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ),
                                ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 32), // Spacing between columns

          // Right Column: Add/Edit Notice Form
          Expanded(
            flex: 2, // Takes less space
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _editingNotice == null ? 'Add New Notice' : 'Edit Notice',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade800, // Primary color for form title
                            ),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: 'Title',
                          hintText: 'Enter notice title',
                          border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                          filled: true,
                          fillColor: Colors.grey[100],
                        ),
                        validator: (v) => (v == null || v.isEmpty) ? 'Title is required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _messageController,
                        minLines: 5,
                        maxLines: 10,
                        decoration: InputDecoration(
                          labelText: 'Message',
                          hintText: 'Enter notice message',
                          border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                          filled: true,
                          fillColor: Colors.grey[100],
                          alignLabelWithHint: true, // Aligns label to top for multiline
                        ),
                        validator: (v) => (v == null || v.isEmpty) ? 'Message is required' : null,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveNotice,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _editingNotice == null ? Colors.green : Colors.blue, // Green for Add, Blue for Update
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : Text(
                                  _editingNotice == null ? 'Add Notice' : 'Update Notice',
                                  style: const TextStyle(fontSize: 18),
                                ),
                        ),
                      ),
                      if (_editingNotice != null) ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: _isLoading ? null : _clearForm,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.grey,
                              side: const BorderSide(color: Colors.grey),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                            ),
                            child: const Text('Cancel Edit', style: TextStyle(fontSize: 18)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}