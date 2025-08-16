import 'package:flutter/material.dart';

class RoutineModel {
  final String id;
  final String name;
  final TimeOfDay begin;
  final TimeOfDay end;
  final List<String> days;
  final List<Map<String, dynamic>> devices;
  final bool isEnabled;


  RoutineModel({
    this.id = '',
    required this.name,
    required this.begin,
    required this.end,
    required this.days,
    required this.devices,
    this.isEnabled = true, // القيمة الافتراضية
  });


  factory RoutineModel.fromMap(Map<String, dynamic> data, String docId) {
    final beginParts = (data['begin'] as String).split(":");
    final endParts = (data['end'] as String).split(":");

    return RoutineModel(
      id: docId,
      name: data['name'] ?? '',
      begin: TimeOfDay(
        hour: int.tryParse(beginParts[0]) ?? 0,
        minute: int.tryParse(beginParts[1]) ?? 0,
      ),
      end: TimeOfDay(
        hour: int.tryParse(endParts[0]) ?? 0,
        minute: int.tryParse(endParts[1]) ?? 0,
      ),
      days: List<String>.from(data['days'] ?? []),
      devices: List<Map<String, dynamic>>.from(data['devices'] ?? []),
      isEnabled: data['isEnabled'] ?? true,
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'begin': '${begin.hour.toString().padLeft(2, '0')}:${begin.minute.toString().padLeft(2, '0')}',
      'end': '${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}',
      'days': days,
      'devices': devices,
      'isEnabled': isEnabled,
    };
  }

}

