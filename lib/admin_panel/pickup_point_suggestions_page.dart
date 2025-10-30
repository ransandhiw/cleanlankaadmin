import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_map/flutter_map.dart'; // Import flutter_map
import 'package:latlong2/latlong.dart'; // Import latlong2
// Assuming common_widgets.dart provides your custom colors
// If not, define them here or replace with standard Material colors
// import 'package:clean_lanka/common_widgets.dart';

// Placeholder for colors if common_widgets.dart is not available in admin panel
const Color primaryGreen = Color(0xFF4CAF50); // Example primary green
const Color secondaryBlue = Color(0xFF3F51B5); // Example secondary blue (deep purple from main.dart)
const Color lightIndigo = Color(0xFFC5CAE9); // Example light indigo

class PickupPointSuggestionsPage extends StatefulWidget {
  const PickupPointSuggestionsPage({super.key});

  @override
  State<PickupPointSuggestionsPage> createState() => _PickupPointSuggestionsPageState();
}

class _PickupPointSuggestionsPageState extends State<PickupPointSuggestionsPage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _suggestions = [];

  // Controllers for the right panel for viewing/editing suggestion details
  final TextEditingController _locationNameController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController(); // For the 'reason' column

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>(); // Form key for the right panel form
  Map<String, dynamic>? _selectedSuggestion; // To hold the currently selected suggestion

  // Map controllers and marker for FlutterMap
  final MapController _mapController = MapController();
  Marker? _mapMarker; // To display the marker for the selected suggestion
  // Removed _pendingMapCenter as we will use addPostFrameCallback directly

  // Define allowed statuses for the dropdown
  final List<String> _allowedStatuses = ['Pending', 'Reviewed', 'Approved', 'Rejected'];

  @override
  void initState() {
    super.initState();
    _loadSuggestions();
    // Removed _mapController.onReady.then(...) as it seems to be causing issues
    // We will rely on WidgetsBinding.instance.addPostFrameCallback for map movement
  }

  @override
  void dispose() {
    _locationNameController.dispose();
    _reasonController.dispose();
    _mapController.dispose(); // Dispose the map controller
    super.dispose();
  }

  Future<void> _loadSuggestions() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _supabase
          .from('pickup_points_with_votes')
          .select('id, location_name, latitude, longitude, status, reason, vote_count, created_at')
          .order('created_at', ascending: false);

      if (!mounted) return;
      setState(() {
        _suggestions = List<Map<String, dynamic>>.from(data);
      });
    } on PostgrestException catch (e) {
      _error = 'Failed to load pickup point suggestions: ${e.message}';
      debugPrint('PostgrestException during load suggestions: ${e.message}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${_error!}'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      _error = 'Unexpected error: $e';
      debugPrint('Unexpected error during load suggestions: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${_error!}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Function to update a suggestion (e.g., change status, reason)
  Future<void> _updateSuggestion() async {
    if (!_formKey.currentState!.validate() || _selectedSuggestion == null) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final String pointIdToUpdate = _selectedSuggestion!['id'].toString();
      await _supabase
          .from('pickup_points') // Update the base table, not the view
          .update({
            'status': _selectedSuggestion!['status'], // Status is updated via dropdown
            'reason': _reasonController.text.trim(),
          })
          .eq('point_id', pointIdToUpdate);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suggestion updated successfully!'), backgroundColor: Colors.green),
        );
      }
      _clearForm(); // Clear form after update
      await _loadSuggestions(); // Reload suggestions
    } on PostgrestException catch (e) {
      debugPrint('PostgrestException during update suggestion: ${e.message}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Update failed: ${e.message}'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint('Unexpected error during update suggestion: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unexpected error during update: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Function to delete a suggestion
  Future<void> _deleteSuggestion(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this pickup point suggestion?'),
        actions: [
          TextButton(
            onPressed: () {
              if (!dialogContext.mounted) return;
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!dialogContext.mounted) return;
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
      _isLoading = true;
    });

    try {
      await _supabase.from('pickup_points').delete().eq('point_id', id.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suggestion deleted successfully!'), backgroundColor: Colors.green),
        );
      }
      _clearForm(); // Clear form if the deleted one was selected
      await _loadSuggestions();
    } on PostgrestException catch (e) {
      debugPrint('PostgrestException during delete suggestion: ${e.message}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Delete failed: ${e.message}'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint('Unexpected error during delete suggestion: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unexpected error during delete: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Function to select a suggestion for viewing/editing in the right panel
  void _selectSuggestion(Map<String, dynamic> suggestion) {
    setState(() {
      _selectedSuggestion = suggestion;
      _locationNameController.text = suggestion['location_name']?.toString() ?? '';
      _reasonController.text = suggestion['reason']?.toString() ?? '';

      // Update map marker
      final double? lat = suggestion['latitude'] as double?;
      final double? lng = suggestion['longitude'] as double?;
      if (lat != null && lng != null) {
        final LatLng selectedLatLng = LatLng(lat, lng);
        _mapMarker = Marker(
          point: selectedLatLng,
          width: 80.0,
          height: 80.0,
          child: const Icon(
            Icons.location_on,
            color: Colors.red,
            size: 40.0,
          ),
        );
        // Schedule the map movement for after the current frame is built
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) { // Check mounted again before moving
            _mapController.move(selectedLatLng, 13.0);
          }
        });
      } else {
        _mapMarker = null; // No marker if coordinates are missing
      }
    });
  }

  // Function to clear the right panel form
  void _clearForm() {
    setState(() {
      _selectedSuggestion = null;
      _locationNameController.clear();
      _reasonController.clear();
      _mapMarker = null; // Clear map marker
      // Reset map view to a default location when form is cleared
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _mapController.move(const LatLng(7.8731, 80.7718), 7.0); // Reset to Sri Lanka center
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Column: Suggestions List/Table
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pickup Point Suggestions',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade800, // Secondary color
                      ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null
                          ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                          : _suggestions.isEmpty
                              ? Center(
                                  child: Text(
                                    'No pickup point suggestions found.',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey),
                                  ),
                                )
                              : Card(
                                  elevation: 6,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width * 0.5),
                                      child: DataTable(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(color: Colors.grey.shade300, width: 1),
                                        ),
                                        headingRowColor: WidgetStateProperty.resolveWith<Color?>(
                                          (Set<WidgetState> states) {
                                            return Colors.green.shade100; // Light green
                                          },
                                        ),
                                        dataRowColor: WidgetStateProperty.resolveWith<Color?>(
                                          (Set<WidgetState> states) {
                                            return Colors.white;
                                          },
                                        ),
                                        columnSpacing: 40,
                                        horizontalMargin: 20,
                                        columns: const [
                                          DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                                          DataColumn(label: Text('Location Name', style: TextStyle(fontWeight: FontWeight.bold))),
                                          DataColumn(label: Text('Votes', style: TextStyle(fontWeight: FontWeight.bold))),
                                          DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                                          DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                                        ],
                                        rows: _suggestions.map((s) {
                                          final createdAt = s['created_at'] != null
                                              ? DateTime.parse(s['created_at']).toLocal().toString().split(' ')[0]
                                              : 'N/A';
                                          return DataRow(
                                            cells: [
                                              DataCell(Text(createdAt)),
                                              DataCell(Text(s['location_name']?.toString() ?? 'N/A')),
                                              DataCell(Text(s['vote_count']?.toString() ?? '0')),
                                              DataCell(Text(s['status']?.toString() ?? 'Pending')), // Display status
                                              DataCell(Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  IconButton(
                                                    icon: const Icon(Icons.visibility, color: Colors.grey),
                                                    tooltip: 'View/Edit Details',
                                                    onPressed: () => _selectSuggestion(s), // Select for right panel
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(Icons.delete, color: Colors.red),
                                                    tooltip: 'Delete Suggestion',
                                                    onPressed: () => _deleteSuggestion(s['id'].toString()), // Use 'id' from view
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

          // Right Column: Suggestion Details / Map
          Expanded(
            flex: 2,
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: SingleChildScrollView( // Added SingleChildScrollView here to prevent overflow
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min, // Changed to MainAxisSize.min
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedSuggestion == null ? 'Select a Suggestion' : 'Suggestion Details',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade800, // Primary color
                              ),
                        ),
                        const SizedBox(height: 24),
                        if (_selectedSuggestion == null)
                          const Center(
                            child: Text(
                              'Click on a suggestion to view/edit its details and map location.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        else ...[
                          TextFormField(
                            controller: _locationNameController,
                            decoration: InputDecoration(
                              labelText: 'Location Name',
                              hintText: 'Suggested location name',
                              border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                              filled: true,
                              fillColor: Colors.grey[100],
                            ),
                            readOnly: true, // Location name is read-only
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _reasonController,
                            decoration: InputDecoration(
                              labelText: 'Reason (if any)',
                              hintText: 'Reason for suggestion',
                              border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                              filled: true,
                              fillColor: Colors.grey[100],
                              alignLabelWithHint: true,
                            ),
                            minLines: 3,
                            maxLines: 6,
                          ),
                          const SizedBox(height: 16),
                          // Dropdown for Status
                          DropdownButtonFormField<String>(
                            value: _allowedStatuses.contains(_selectedSuggestion!['status']?.toString())
                                ? _selectedSuggestion!['status']?.toString()
                                : 'Pending',
                            decoration: InputDecoration(
                              labelText: 'Status',
                              border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                              filled: true,
                              fillColor: Colors.grey[100],
                            ),
                            items: _allowedStatuses
                                .map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              setState(() {
                                _selectedSuggestion!['status'] = newValue;
                              });
                            },
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _updateSuggestion,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(vertical: 15),
                              ),
                              child: _isLoading
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : const Text(
                                      'Update Suggestion Status/Reason',
                                      style: TextStyle(fontSize: 18),
                                    ),
                            ),
                          ),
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
                              child: const Text('Clear Form', style: TextStyle(fontSize: 18)),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Location on Map',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          // FlutterMap Integration
                          Container(
                            height: 300, // Fixed height for the map
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: ClipRRect( // Clip the map to rounded corners
                              borderRadius: BorderRadius.circular(10),
                              child: FlutterMap(
                                mapController: _mapController,
                                options: MapOptions(
                                  initialCenter: _selectedSuggestion != null && _selectedSuggestion!['latitude'] != null && _selectedSuggestion!['longitude'] != null
                                      ? LatLng(_selectedSuggestion!['latitude'], _selectedSuggestion!['longitude'])
                                      : const LatLng(7.8731, 80.7718), // Default to center of Sri Lanka
                                  initialZoom: _selectedSuggestion != null ? 13.0 : 7.0, // Zoom in if a suggestion is selected
                                  interactionOptions: InteractionOptions( // Removed 'const' keyword
                                    flags: InteractiveFlag.all & ~InteractiveFlag.doubleTapZoom, // Allow all interaction except double tap zoom
                                  ),
                                ),
                                children: [
                                  TileLayer(
                                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                    userAgentPackageName: 'com.example.clean_lanka_admin', // Your package name
                                  ),
                                  if (_mapMarker != null)
                                    MarkerLayer(
                                      markers: [_mapMarker!],
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: Text(
                              'Votes: ${_selectedSuggestion!['vote_count']?.toString() ?? '0'}', // Display votes below map
                              style: const TextStyle(color: Colors.grey, fontSize: 14),
                            ),
                          ),
                        ],
                      ],
                    ),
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
