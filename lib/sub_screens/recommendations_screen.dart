import 'package:energy_monitoring_app/screens/devices_control_screen.dart';
import 'package:energy_monitoring_app/services/recommendations_service.dart';
import 'package:flutter/material.dart';

class RecommendationsScreen extends StatelessWidget {
  final RecommendationsService service = RecommendationsService();

  RecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const DeviceScreen()),
              );
            },
        ),
        title: const Text("Recommendations")
      ),
      body: FutureBuilder<List<Recommendation>>(
        future: service.fetchRecommendations(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final recommendations = snapshot.data!;
          return ListView.builder(
            itemCount: recommendations.length,
            itemBuilder: (context, index) {
              final item = recommendations[index];
              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(item.device),
                  subtitle: Text(item.recommendations),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('⚡ ${item.predictedEnergy} kWh'),
                      Text('💰 \$${item.predictedCost.toStringAsFixed(2)}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
