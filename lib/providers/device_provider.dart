import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import '../modeles/device_model.dart';

class DevicesProvider with ChangeNotifier {
  List<Device> _devices = [];

  List<Device> get devices => _devices;


  DevicesProvider() {
    listenToDevices();
  }

  List<Map<String, dynamic>> getActiveDeviceDurations() {
    return _devices
        .where((device) => device.status == 'On' && device.usageDuration != null)
        .map((device) => {
      'name': device.name,
      'duration': device.usageDuration!.toDouble(),
    })
        .toList();
  }
  void listenToDevices() async {
    final db = FirebaseDatabase.instance.ref();
    db.child('Devices').onValue.listen((event) async {
      final deviceTypesSnap = await db.child('Device_Type').get();
      final roomsSnap = await db.child('Rooms').get();
      final usageSnap = await db.child('DeviceUsages').get();


      final devicesData = event.snapshot.value as List?;
      final deviceTypesData = deviceTypesSnap.value as List?;
      final roomsData = roomsSnap.value as List?;
      final usageData = usageSnap.value as Map?;

      if (devicesData == null || deviceTypesData == null || roomsData == null) return;

      final Map<int, Map<String, dynamic>> latestUsages = {};

      if (usageData != null) {
        usageData.forEach((key, value) {
          if (value is Map) {
            final map = Map<String, dynamic>.from(value);
            final deviceId = map['device_id'];
            if (deviceId is int || (deviceId is double && deviceId == deviceId.toInt())) {
              final id = deviceId is int ? deviceId : deviceId.toInt();
              final usage = (map['usageDurationMinutes'] ?? 0).toDouble();
              DateTime? timestamp;
              try {
                timestamp = map['startTime'] != null
                    ? DateFormat('M/d/yyyy HH:mm').parse(map['startTime'])
                    : null;
              } catch (_) {}

              latestUsages[id] = {
                'duration': usage,
                'timestamp': timestamp,
              };
            }
          }
        });
      }

      _devices = devicesData
          .where((e) => e != null && e is Map && e['id'] != null)
          .map((e) {
        final device = Map<String, dynamic>.from(e);
        final id = device['id'];
        final usageInfo = latestUsages[id] ?? {};
        final roomName = (device['room_id'] != null && device['room_id'] < roomsData.length && roomsData[device['room_id']] != null)
            ? roomsData[device['room_id']]['name'] ?? 'Unknown'
            : 'Unknown';
        final deviceType = (device['device_type_id'] != null && device['device_type_id'] < deviceTypesData.length && deviceTypesData[device['device_type_id']] != null)
            ? deviceTypesData[device['device_type_id']]['type'] ?? 'Unknown'
            : 'Unknown';
        return Device.fromMap(
          device,
          roomName,
          deviceType,
          usageInfo['duration'],
          usageInfo['timestamp'],
        );
      })
          .toList();

      notifyListeners();
    });
  }



  Future<void> toggleDeviceStatus(Device device, bool turnOn) async {
    final newStatus = turnOn ? 'On' : 'Off';
    final db = FirebaseDatabase.instance.ref();
    try {
      await db.child('Devices').child(device.id.toString()).update({
        'status': newStatus,
      });
    } catch (e) {
      debugPrint('Error updating status: $e');
    }
  }

  Future<void> toggleCategoryDevices(List<Device> devices, bool turnOn) async {
    for (var d in devices) {
      await toggleDeviceStatus(d, turnOn);
    }
  }

  List<MapEntry<DateTime, double>> getEnergyStats(String filter) {
    final Map<DateTime, double> grouped = {};


    for (final device in _devices) {
      if (device.timestamp == null || device.usageDuration == null) continue;

      DateTime ts = device.timestamp!;
      double energy = (device.power * device.usageDuration! * 60) / 1000; // kWh

      late DateTime key;
      switch (filter) {
        case 'Hourly':
          key = DateTime(ts.year, ts.month, ts.day, ts.hour);
          break;
        case 'Daily':
          key = DateTime(ts.year, ts.month, ts.day);
          break;
        case 'Weekly':
          key = ts.subtract(Duration(days: ts.weekday - 1));
          key = DateTime(key.year, key.month, key.day);
          break;
        case 'Monthly':
          key = DateTime(ts.year, ts.month);
          break;
        default:
          key = DateTime(ts.year, ts.month, ts.day);
      }

      grouped.update(key, (v) => v + energy, ifAbsent: () => energy);
    }

    final sorted = grouped.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return sorted;
  }

  List<DateTime> getEnergyTimestamps(String filter) {
    return getEnergyStats(filter).map((e) => e.key).toList();
  }

  List<double> getEnergyValues(String filter) {
    return getEnergyStats(filter).map((e) => e.value).toList();
    }
}
