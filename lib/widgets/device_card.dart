import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modeles/device_model.dart';
import '../providers/device_provider.dart';

class DeviceCard extends StatelessWidget {
  final Device device;
  const DeviceCard({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    final isOn = device.status.toLowerCase() == 'on';
    final deviceProvider = Provider.of<DevicesProvider>(context, listen: false);


    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: isOn ? Colors.green[50] : Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isOn ? Colors.green : Colors.grey,
          width: 1.5,
        ),
      ),
      child: ListTile(
        leading: Icon(
          _getIcon(device.deviceType),
          size: 32,
          color: isOn ? Colors.green : Colors.grey,
        ),
        title: Text(device.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Room: ${device.roomName}\nPower: ${device.power.toStringAsFixed(0)} W'),
        trailing: Switch(
          value: isOn,
          onChanged: (value) {
            deviceProvider.toggleDeviceStatus(device, value);
          },
          activeColor: Colors.green,
        ),
      ),
    );
  }

  IconData _getIcon(String type) {
    final lower = type.toLowerCase();
    if (lower.contains('light')) return Icons.lightbulb_outline;
    if (lower.contains('cool') || lower.contains('fan')) return Icons.ac_unit;
    if (lower.contains('heat')) return Icons.fireplace;
    if (lower.contains('clean')) return Icons.cleaning_services;
    if (lower.contains('cook') || lower.contains('stove')) return Icons.kitchen;
    if (lower.contains('tv') || lower.contains('entertain')) return Icons.tv;
    if (lower.contains('electronic')) return Icons.electrical_services;
    return Icons.devices_other;
  }
}

