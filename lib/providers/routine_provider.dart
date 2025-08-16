import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import '../modeles/routine_model.dart';

class RoutineProvider with ChangeNotifier {
  final List<RoutineModel> _routines = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DatabaseReference _rtdb = FirebaseDatabase.instance.ref();
  Timer? _executorTimer;

  List<RoutineModel> get routines => [..._routines];

  RoutineProvider() {
    fetchRoutines();
    startExecutor();
  }

  Future<void> fetchRoutines() async {
    try {
      final snapshot = await _firestore.collection('routines').get();
      _routines.clear();
      for (var doc in snapshot.docs) {
        _routines.add(RoutineModel.fromMap(doc.data(), doc.id));
      }
      notifyListeners();
    } catch (e) {
      print("❌ خطأ أثناء جلب الروتينات: $e");
    }
  }

  Future<void> addRoutine(RoutineModel routine) async {
    try {
      final docRef = await _firestore.collection('routines').add(routine.toMap());
      final newRoutine = RoutineModel.fromMap(routine.toMap(), docRef.id);
      _routines.add(newRoutine);
      notifyListeners();
    } catch (e) {
      print("❌ خطأ أثناء إضافة الروتين: $e");
    }
  }

  Future<void> updateRoutine(String id, RoutineModel routine) async {
    try {
      await _firestore.collection('routines').doc(id).update(routine.toMap());
      final index = _routines.indexWhere((r) => r.id == id);
      if (index != -1) {
        _routines[index] = routine;
        notifyListeners();
      }
    } catch (e) {
      print("❌ خطأ أثناء تعديل الروتين: $e");
    }
  }

  Future<void> deleteRoutine(String id) async {
    try {
      await _firestore.collection('routines').doc(id).delete();
      _routines.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      print("❌ خطأ أثناء حذف الروتين: $e");
    }
  }

  void startExecutor() {
    _executorTimer = Timer.periodic(const Duration(minutes: 1), (_) => _executeRoutines());
  }

  void stopExecutor() {
    _executorTimer?.cancel();
  }


  Future<void> _executeRoutines() async {
    final now = DateTime.now();
    final currentDay = _getDayString(now.weekday);

    try {
      final snapshot = await _firestore
          .collection('routines')
          .where('isEnabled', isEqualTo: true)
          .get();


      for (var doc in snapshot.docs) {
        final data = doc.data();
        final List<dynamic> days = data['days'] ?? [];
        final String begin = data['begin'];
        final String end = data['end'];
        final List<dynamic> devices = data['devices'] ?? [];
        final String routineId = doc.id;

        if (!days.contains(currentDay)) continue;

        final partsBegin = begin.split(':');
        final partsEnd = end.split(':');
        final beginTime = DateTime(now.year, now.month, now.day, int.parse(partsBegin[0]), int.parse(partsBegin[1]));
        final endTime = DateTime(now.year, now.month, now.day, int.parse(partsEnd[0]), int.parse(partsEnd[1]));
        final isInRange = now.isAfter(beginTime) && now.isBefore(endTime);

        for (var device in devices) {
          final String deviceId = device['id'].toString();
          final bool turnOn = device['turnOn'] ?? false;

          final deviceRef = _rtdb.child('Devices/$deviceId');

          final currentSnapshot = await deviceRef.child('status').once();
          final currentStatus = currentSnapshot.snapshot.value?.toString() ?? 'Off';

          final backupRef = _rtdb.child('routineBackups/$routineId/$deviceId');

          if (isInRange) {
            // احفظ النسخة الأصلية لأول مرة فقط
            final backupExists = (await backupRef.once()).snapshot.exists;
            if (!backupExists) {
              await backupRef.set(currentStatus);
            }

            // غير الحالة حسب الروتين
            await deviceRef.update({'status': turnOn ? 'On' : 'Off'});
          } else {
            // ارجع للحالة الأصلية بعد انتهاء الروتين
            final backupSnap = await backupRef.once();
            if (backupSnap.snapshot.exists) {
              final originalStatus = backupSnap.snapshot.value.toString();
              await deviceRef.update({'status': originalStatus});
              await backupRef.remove();
            }
          }
        }
      }
    } catch (e) {
      debugPrint("❌ خطأ أثناء تنفيذ الروتينات: $e");
    }
  }





  String _getDayString(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      case DateTime.sunday:
        return 'Sun';
      default:
        return '';
    }
  }
}

