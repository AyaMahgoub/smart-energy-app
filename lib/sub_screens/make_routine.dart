import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../modeles/routine_model.dart';
import '../../modeles/device_model.dart';
import '../../providers/device_provider.dart';
import '../../providers/routine_provider.dart';

class AddRoutineScreen extends StatefulWidget {
  @override
  _AddRoutineScreenState createState() => _AddRoutineScreenState();
}

class _AddRoutineScreenState extends State<AddRoutineScreen> {
  final _nameController = TextEditingController();
  TimeOfDay _begin = TimeOfDay.now();
  TimeOfDay _end = TimeOfDay.now();
  List<String> _selectedDays = [];
  Map<int, bool> _selectedDeviceIds = {};
  Map<int, bool> _deviceTurnOn = {};
  bool _isEnabled = true;

  final List<String> days = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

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
    );
    if (picked != null) {
      setState(() {
        isBegin ? _begin = picked : _end = picked;
      });
    }
  }

  void _saveRoutine() {
    final devices = _selectedDeviceIds.entries.map((entry) {
      return {
        'id': entry.key,
        'turnOn': _deviceTurnOn[entry.key] ?? true,
      };
    }).toList();

    final routine = RoutineModel(
      name: _nameController.text.trim(),
      begin: _begin,
      end: _end,
      days: _selectedDays,
      devices: devices,
      isEnabled: _isEnabled,
    );

    Provider.of<RoutineProvider>(context, listen: false).addRoutine(routine);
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
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Add Routine"),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: "Routine Name",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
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
                  Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
                                )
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
              onPressed: _saveRoutine,
              icon: const Icon(Icons.save),
              label: const Text("Save Routine"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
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
      ],
    );
  }
}
