import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../modeles/device_model.dart';
import '../../modeles/routine_model.dart';
import '../../providers/device_provider.dart';
import '../../providers/routine_provider.dart';

class EditRoutineScreen extends StatefulWidget {
  final RoutineModel routine;

  const EditRoutineScreen({super.key, required this.routine});

  @override
  State<EditRoutineScreen> createState() => _EditRoutineScreenState();
}

class _EditRoutineScreenState extends State<EditRoutineScreen> {
  late TextEditingController _nameController;
  late TimeOfDay _begin;
  late TimeOfDay _end;
  late List<String> _selectedDays;
  late Map<int, bool> _selectedDeviceIds;
  late Map<int, bool> _deviceTurnOn;
  bool _isEnabled = true;

  final List<String> days = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.routine.name);
    _begin = widget.routine.begin;
    _end = widget.routine.end;
    _selectedDays = List<String>.from(widget.routine.days);
    _isEnabled = widget.routine.isEnabled;

    _selectedDeviceIds = {
      for (var d in widget.routine.devices) d['id'] as int: true
    };
    _deviceTurnOn = {
      for (var d in widget.routine.devices) d['id'] as int: d['turnOn'] ?? true
    };
  }

  void _toggleDay(String day) {
    setState(() {
      _selectedDays.contains(day)
          ? _selectedDays.remove(day)
          : _selectedDays.add(day);
    });
  }

  Future<void> _selectTime(BuildContext context, bool isBegin) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isBegin ? _begin : _end,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.green,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            timePickerTheme: TimePickerThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        isBegin ? _begin = picked : _end = picked;
      });
    }
  }

  void _saveChanges() {
    final updatedDevices = _selectedDeviceIds.entries.map((entry) {
      return {
        'id': entry.key,
        'turnOn': _deviceTurnOn[entry.key] ?? true,
      };
    }).toList();

    if (updatedDevices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one device')),
      );
      return;
    }

    final updatedRoutine = RoutineModel(
      id: widget.routine.id,
      name: _nameController.text.trim(),
      begin: _begin,
      end: _end,
      days: _selectedDays,
      devices: updatedDevices,
      isEnabled: _isEnabled,
    );

    Provider.of<RoutineProvider>(context, listen: false)
        .updateRoutine(widget.routine.id, updatedRoutine);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final devices = Provider.of<DevicesProvider>(context).devices;
    final Map<String, List<Device>> categorized = {};
    for (var d in devices) {
      categorized.putIfAbsent(d.deviceType, () => []).add(d);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Routine"),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: "Add Name",
                filled: true,
                fillColor: Colors.transparent.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: days.map((day) {
                final selected = _selectedDays.contains(day);
                return ChoiceChip(
                  label: Text(day),
                  selected: selected,
                  onSelected: (_) => _toggleDay(day),
                  selectedColor: Colors.green,
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildTimeSelector("Start", _begin, true),
                _buildTimeSelector("End", _end, false),
              ],
            ),
            const SizedBox(height: 16),
            ...categorized.entries.map((entry) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.key,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 2.5,
                    ),
                    itemCount: entry.value.length,
                    itemBuilder: (ctx, i) {
                      final device = entry.value[i];
                      final selected = _selectedDeviceIds[device.id] ?? false;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (selected) {
                              _selectedDeviceIds.remove(device.id);
                            } else {
                              _selectedDeviceIds[device.id] = true;
                              _deviceTurnOn[device.id] = true;
                            }
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: selected ? Colors.green[100] : Colors.white,
                            border: Border.all(color: Colors.green),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  device.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                              if (selected)
                                Switch(
                                  value: _deviceTurnOn[device.id] ?? true,
                                  onChanged: (val) {
                                    setState(() {
                                      _deviceTurnOn[device.id] = val;
                                    });
                                  },
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              );
            }),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Routine Enabled"),
                Switch(
                  value: _isEnabled,
                  onChanged: (val) {
                    setState(() {
                      _isEnabled = val;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _saveChanges,
              icon: const Icon(Icons.save),
              label: const Text("Save Changes"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSelector(String label, TimeOfDay time, bool isBegin) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        ElevatedButton(
          onPressed: () => _selectTime(context, isBegin),
          child: Text(time.format(context)),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).hintColor,
                    ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    isBegin ? Icons.alarm_on : Icons.alarm_off,
                    color: Theme.of(context).primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    time.format(context),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Routine?"),
        content: const Text("Are you sure you want to delete this routine?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Provider.of<RoutineProvider>(context, listen: false)
                  .deleteRoutine(widget.routine.id);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Return to previous screen
            },
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
