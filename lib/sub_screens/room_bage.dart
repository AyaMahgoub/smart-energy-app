import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/room_provider.dart';

class EnergyMonitorScreen extends StatefulWidget {
  final String roomName;

  const EnergyMonitorScreen({super.key, required this.roomName});

  @override
  State<EnergyMonitorScreen> createState() => _EnergyMonitorScreenState();
}

class _EnergyMonitorScreenState extends State<EnergyMonitorScreen> {
  int? touchedIndex;

  @override
  Widget build(BuildContext context) {
    final roomProvider = Provider.of<RoomProvider>(context);
    final devices = roomProvider.roomDevices[widget.roomName] ?? [];
    final double totalPower = devices.fold(
        0.0, (sum, device) => sum + (device['power'] ?? 0).toDouble());
    final double estimatedCost = totalPower * 0.12; // Example cost calculation

    final List<Color> sectionColors = [
      const Color(0xFF4CAF50),
      const Color(0xFF2196F3),
      const Color(0xFFFFC107),
      const Color(0xFFF44336),
      const Color(0xFF9C27B0),
    ];

    List<PieChartSectionData> chartSections = devices.asMap().entries.map((entry) {
      final i = entry.key;
      final device = entry.value;
      final power = (device['power'] ?? 0).toDouble();
      final isTouched = touchedIndex == i;
      final radius = isTouched ? 70.0 : 60.0;

      return PieChartSectionData(
        value: power,
        title: isTouched ? '${power.toStringAsFixed(0)}W' : '',
        color: sectionColors[i % sectionColors.length],
        radius: radius,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.roomName} Energy', style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showEnergyTips(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    context,
                    title: 'Total Power',
                    value: '${totalPower.toStringAsFixed(1)} W',
                    icon: Icons.bolt,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildSummaryCard(
                    context,
                    title: 'Cost',
                    value: '\$${estimatedCost.toStringAsFixed(2)}',
                    icon: Icons.attach_money,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Energy chart
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Energy Distribution',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 240,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PieChart(
                          PieChartData(
                            sections: chartSections,
                            centerSpaceRadius: 70,
                            sectionsSpace: 1,
                            pieTouchData: PieTouchData(
                              touchCallback: (event, response) {
                                setState(() {
                                  if (!event.isInterestedForInteractions ||
                                      response == null ||
                                      response.touchedSection == null) {
                                    touchedIndex = null;
                                  } else {
                                    touchedIndex = response
                                        .touchedSection!.touchedSectionIndex;
                                  }
                                });
                              },
                            ),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${totalPower.toStringAsFixed(1)} W',
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            const Text('Total Usage'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Device list
          Expanded(
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Devices in Room',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: devices.length,
                        itemBuilder: (context, index) {
                          final device = devices[index];
                          final name = device['name'] ?? 'Unknown';
                          final power = (device['power'] ?? 0).toDouble();
                          final percentage = (power / totalPower * 100).toStringAsFixed(1);

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: sectionColors[index % sectionColors.length].withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.electrical_services,
                                    color: sectionColors[index % sectionColors.length]),
                              ),
                              title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('$percentage% of total usage'),
                              trailing: Chip(
                                label: Text('${power.toStringAsFixed(0)} W'),
                                backgroundColor: sectionColors[index % sectionColors.length].withOpacity(0.1),
                                labelStyle: TextStyle(
                                  color: sectionColors[index % sectionColors.length],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onTap: () {
                                setState(() {
                                  touchedIndex = index;
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, {required String title, required String value, required IconData icon}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEnergyTips(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Energy Saving Tips'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('• Turn off devices when not in use'),
            SizedBox(height: 8),
            Text('• Use energy-efficient appliances'),
            SizedBox(height: 8),
            Text('• Unplug chargers when not needed'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
