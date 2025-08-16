import 'dart:convert';
import 'package:http/http.dart' as http;

class Recommendation {
  final String device;
  final String timestamp;
  final double predictedEnergy;
  final double predictedCost;
  final int efficiencyScore;
  final double usageMinutes;
  final String recommendations;

  Recommendation({
    required this.device,
    required this.timestamp,
    required this.predictedEnergy,
    required this.predictedCost,
    required this.efficiencyScore,
    required this.usageMinutes,
    required this.recommendations,
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) {
    return Recommendation(
      device: json['device'],
      timestamp: json['timestamp'],
      predictedEnergy: json['predicted_energy_kwh'],
      predictedCost: json['predicted_cost'],
      efficiencyScore: json['efficiency_score'],
      usageMinutes: json['usage_duration_minutes'],
      recommendations: json['recommendations'],
    );
  }
}

class RecommendationsService {
  final String url = 'https://drive.google.com/uc?id=1axTpAGdmfDvwPc2sH36XoBTE1dyNNhOQ';

  Future<List<Recommendation>> fetchRecommendations() async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      List data = jsonData['recommendations'];
      return data.map((item) => Recommendation.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load recommendations');
    }
  }
}