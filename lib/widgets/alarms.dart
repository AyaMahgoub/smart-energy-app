import 'package:energy_monitoring_app/services/alarm_service.dart';
import 'package:flutter/material.dart';

class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key});

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  AlarmService service = AlarmService();
  Alarm? currentAlarm;

  @override
  void initState() {
    super.initState();
    fetchAlarm();
  }

  void fetchAlarm() async {
    final alarm = await service.fetchLatestAlarm();
    setState(() {
      currentAlarm = alarm;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Current Alarm")),
      body: currentAlarm == null
          ? const Center(child: Text("No alarms detected"))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(currentAlarm!.alertMessage),
            ),
    );
  }
}
