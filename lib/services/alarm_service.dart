import 'dart:convert';
import 'package:http/http.dart' as http;


class Alarm {
  final String alertMessage;

  Alarm({required this.alertMessage});

  factory Alarm.fromJson(Map<String, dynamic> json) {
    return Alarm(alertMessage: json['Alert_Message']);
  }
}


class AlarmService {

  final String jsonUrl = 'https://drive.google.com/uc?id=1VooI0hLUPgZYoC3g6-B-bLYDPhic-p4d';

  Future<Alarm?> fetchLatestAlarm() async {
    try {
      final response = await http.get(Uri.parse(jsonUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final anomalies = data['anomalies'] as List;
        if (anomalies.isNotEmpty) {
          return Alarm.fromJson(anomalies[0]);
        }
      } else {
        print('⚠️ HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching alarm: $e');
    }
    return null;
  }
}

