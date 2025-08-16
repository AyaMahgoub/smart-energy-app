import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class RoomProvider with ChangeNotifier {
  Map<String, List<Map<String, dynamic>>> roomDevices = {};

  Future<void> fetchRoomsAndDevices() async {
    final ref = FirebaseDatabase.instance.ref();
    final snapshot = await ref.get();


    if (!snapshot.exists) return;

    final data = snapshot.value as Map<dynamic, dynamic>;

// تحقق من وجود Rooms و Devices
    if (data['Rooms'] == null || data['Devices'] == null) return;

    final roomsList = List.from(data['Rooms']);
    final devicesList = List.from(data['Devices']);

    final roomNames = <int, String>{};

    for (var room in roomsList) {
      if (room != null &&
          room['id'] != null &&
          room['name'] != null &&
          room['id'] is int &&
          room['name'] is String) {
        roomNames[room['id']] = room['name'];
      }
    }

    final roomDevicesMap = <String, List<Map<String, dynamic>>>{};

    for (var device in devicesList) {
      if (device != null &&
          device['room_id'] != null &&
          device['name'] != null &&
          device['powerW'] != null &&
          roomNames.containsKey(device['room_id'])) {
        final roomName = roomNames[device['room_id']]!;
        roomDevicesMap.putIfAbsent(roomName, () => []).add({
          'name': device['name'],
          'power': (device['powerW'] as num).toDouble(),
          'status': device['status'],
        });
      }
    }

    roomDevices = roomDevicesMap;
    notifyListeners();
  }
}

