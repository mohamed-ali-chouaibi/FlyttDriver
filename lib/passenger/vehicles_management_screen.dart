import 'package:flutter/material.dart';
import '../utils/theme_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
class VehiclesManagementScreen extends StatefulWidget {
  const VehiclesManagementScreen({Key? key}) : super(key: key);
  @override
  State<VehiclesManagementScreen> createState() => _VehiclesManagementScreenState();
}
class _VehiclesManagementScreenState extends State<VehiclesManagementScreen> {
  List<Map<String, dynamic>> vehicles = [];
  bool _isLoading = true;
  @override
  void initState() {
    super.initState();
    _fetchVehicles();
  }
  Future<void> _fetchVehicles() async {
    setState(() => _isLoading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final response = await Supabase.instance.client
            .from('vehicles')
            .select('*')
            .eq('driver_uid', user.id)
            .order('created_at', ascending: false);
        setState(() {
          vehicles = List<Map<String, dynamic>>.from(response);
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }
  Future<void> _addVehicle() async {
    final newVehicle = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddEditVehicleSheet(),
    );
    if (newVehicle != null) {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final inserted = await Supabase.instance.client
            .from('vehicles')
            .insert({
              'driver_uid': user.id,
              'name': newVehicle['name'],
              'model': newVehicle['model'],
              'plate': newVehicle['plate'],
              'color': newVehicle['color'],
            })
            .select()
            .single();
        setState(() {
          vehicles.insert(0, inserted);
        });
      }
    }
  }
  Future<void> _editVehicle(int index) async {
    final updatedVehicle = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddEditVehicleSheet(vehicle: vehicles[index]),
    );
    if (updatedVehicle != null) {
      final id = vehicles[index]['id'];
      final updated = await Supabase.instance.client
          .from('vehicles')
          .update({
            'name': updatedVehicle['name'],
            'model': updatedVehicle['model'],
            'plate': updatedVehicle['plate'],
            'color': updatedVehicle['color'],
          })
          .eq('id', id)
          .select()
          .single();
      setState(() {
        vehicles[index] = updated;
      });
    }
  }
  Future<void> _deleteVehicle(int index) async {
    final id = vehicles[index]['id'];
    await Supabase.instance.client.from('vehicles').delete().eq('id', id);
    setState(() {
      vehicles.removeAt(index);
    });
  }
  @override
  Widget build(BuildContext context) {
    final Color darkBg = RydyColors.darkBg;
    final Color cardBg = RydyColors.cardBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: darkBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'My Vehicles',
          style: TextStyle(
            color: RydyColors.textColor,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        toolbarHeight: 60,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: textColor))
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              children: [
                ...vehicles.asMap().entries.map((entry) {
                  final i = entry.key;
                  final v = entry.value;
                  return GestureDetector(
                    onTap: () => _editVehicle(i),
                    onLongPress: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete Vehicle'),
                          content: const Text('Are you sure you want to delete this vehicle?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: const Text('Delete', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await _deleteVehicle(i);
                      }
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.10),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: subText.withOpacity(0.13),
                            child: Icon(Icons.directions_car, color: textColor, size: 28),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  v['name'] ?? '',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19, color: textColor, letterSpacing: -0.5),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      v['model'] ?? '',
                                      style: TextStyle(color: subText, fontWeight: FontWeight.w500, fontSize: 15),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      v['plate'] ?? '',
                                      style: TextStyle(color: subText, fontWeight: FontWeight.w500, fontSize: 15),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      v['color'] ?? '',
                                      style: TextStyle(color: subText, fontWeight: FontWeight.w500, fontSize: 15),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: subText, size: 28),
                        ],
                      ),
                    ),
                  );
                }),
                if (vehicles.isEmpty)
                  Center(
                    child: Text('No vehicles added yet.', style: TextStyle(color: subText, fontSize: 17)),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: cardBg,
        onPressed: _addVehicle,
        child: Icon(Icons.add, color: textColor),
        tooltip: 'Add Vehicle',
      ),
    );
  }
}
class _AddEditVehicleSheet extends StatefulWidget {
  final Map<String, dynamic>? vehicle;
  const _AddEditVehicleSheet({this.vehicle});
  @override
  State<_AddEditVehicleSheet> createState() => _AddEditVehicleSheetState();
}
class _AddEditVehicleSheetState extends State<_AddEditVehicleSheet> {
  late TextEditingController nameController;
  late TextEditingController modelController;
  late TextEditingController plateController;
  late TextEditingController colorController;
  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.vehicle?['name'] ?? '');
    modelController = TextEditingController(text: widget.vehicle?['model'] ?? '');
    plateController = TextEditingController(text: widget.vehicle?['plate'] ?? '');
    colorController = TextEditingController(text: widget.vehicle?['color'] ?? '');
  }
  @override
  void dispose() {
    nameController.dispose();
    modelController.dispose();
    plateController.dispose();
    colorController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final Color cardBg = RydyColors.cardBg;
    final Color darkBg = RydyColors.darkBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.10), blurRadius: 24, offset: const Offset(0, -4)),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: darkBg,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              widget.vehicle == null ? 'Add Vehicle' : 'Edit Vehicle',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _buildTextField('Vehicle Name', nameController, textColor, subText, cardBg),
            const SizedBox(height: 14),
            _buildTextField('Model', modelController, textColor, subText, cardBg),
            const SizedBox(height: 14),
            _buildTextField('Plate Number', plateController, textColor, subText, cardBg),
            const SizedBox(height: 14),
            _buildTextField('Color', colorController, textColor, subText, cardBg),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, {
                    'name': nameController.text.trim(),
                    'model': modelController.text.trim(),
                    'plate': plateController.text.trim(),
                    'color': colorController.text.trim(),
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkBg,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 0,
                ),
                child: Text(
                  widget.vehicle == null ? 'Add Vehicle' : 'Save Changes',
                  style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildTextField(String label, TextEditingController controller, Color textColor, Color subText, Color fillColor) {
    return TextField(
      controller: controller,
      style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 17),
      cursorColor: textColor,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: subText, fontWeight: FontWeight.w500),
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: textColor, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      ),
    );
  }
} 