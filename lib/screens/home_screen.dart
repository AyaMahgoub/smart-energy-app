import 'package:provider/provider.dart';
import '../providers/device_provider.dart';
import '../sub_screens/room_bage.dart';
import '../providers/room_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart'; // للتنسيق التاريخ
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedPeriod = 'Weekly';
  final List<String> periods = ['Hourly', 'Daily', 'Weekly', 'Monthly'];

  String? selectedDeviceName;
  double? selectedDuration;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RoomProvider>(context, listen: false).fetchRoomsAndDevices();
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.green.shade200,
        title: const Text("Home"),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined,
                color: Colors.black54),
            onPressed: () {
              showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 5),
              _buildEnergyCards(),
              const SizedBox(height: 24),
              //_buildPeriodFilter(),
              const SizedBox(height: 24),
              _buildUsageDurationChart(),
              _buildRoomsPieChart(), //
              // هنا pie chart
              const SizedBox(height: 24),
              const Text(
                'Rooms',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),
              _buildRoomList(),
            ],
          ),
        ),
      ),


    );
  }



  Widget _buildEnergyCards() {
    final roomProvider = Provider.of<RoomProvider>(context);
    double totalPower = roomProvider.roomDevices.values.fold(
        0.0,
            (sum, devices) =>
        sum +
            devices.fold(
                0.0, (subSum, device) => subSum + (device['power'] ?? 0)));
    int totalPowerAsInt = totalPower.toInt(); // تحويل إلى int
    return Row(
      children: [
        Expanded(
          child: buildStatCard(
            'Usage',
            '$totalPowerAsInt W',
            Colors.blue.shade200,
            Icons.bolt,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: buildStatCard(
            'Cost',
            '\$${(roomProvider.roomDevices.values.fold(0.0, (sum, devices) => sum + devices.fold(0.0, (subSum, device) => subSum + ((device['power'] ?? 0) * 0.12)))).toStringAsFixed(2)}',
            Colors.green.shade200,
            Icons.attach_money,
          ),
        ),
      ],
    );
  }

  Widget buildStatCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.black54),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomsPieChart() {
    final roomProvider = Provider.of<RoomProvider>(context);
    final roomsData = roomProvider.roomDevices;

    if (roomsData.isEmpty) {
      return const Center(child: Text('No room data available'));
    }

    // نحسب إجمالي الطاقة ونجهز البيانات
    final roomConsumptions = <String, double>{};
    double total = 0;

    roomsData.forEach((room, devices) {
      final roomTotal = devices.fold<double>(
        0,
            (sum, device) => sum + (device['power'] ?? 0),
      );
      if (roomTotal > 0) {
        roomConsumptions[room] = roomTotal;
        total += roomTotal;
      }
    });

    final sections = roomConsumptions.entries.map((entry) {
      final percentage = (entry.value / total) * 100;
      return PieChartSectionData(
        value: entry.value,
        title: '${entry.key}\n${percentage.toStringAsFixed(1)}%',
        color: Colors.primaries[roomConsumptions.keys.toList().indexOf(entry.key) % Colors.primaries.length],
        radius: 60,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();

    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Energy per Room',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: PieChart(PieChartData(
              sections: sections,
              centerSpaceRadius: 30,
              sectionsSpace: 2,
            )),

          ),
        ],
      ),
    );
  }


  Widget _buildUsageDurationChart() {
    final provider = Provider.of<DevicesProvider>(context);
    final devices = provider.devices.where((d) => d.status == 'On' && d.usageDuration != null).toList();

    if (devices.isEmpty) {
      return const Text('No active devices.');
    }

    final spots = <FlSpot>[];
    final labels = <String>[];
    for (int i = 0; i < devices.length; i++) {
      spots.add(FlSpot(i.toDouble(), devices[i].usageDuration!));
      labels.add(devices[i].name);
    }

    return Column(
      children: [
        Container(
          height: 250,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
            ],
          ),
          child: LineChart(
              LineChartData(
                gridData: FlGridData(show: true), // لو عايزة الخطوط الخلفية
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false), // ❌ يخفي أرقام y-axis
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false), // اختياري
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
// هنا تحطي أي اسم للجهاز أو وقت الاستخدام على حسب index
                        return Text(
                          'Device ${value.toInt()}',
                          style: TextStyle(fontSize: 10),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    isCurved: false,
                    barWidth: 3,
                    color: Colors.green,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(show: false),
                    spots: spots,
                  ),
                ],
              )


          ),
        ),
        const SizedBox(height: 10),
        if (selectedDeviceName != null)
          Text(
            'Selected: $selectedDeviceName\nUsage: ${selectedDuration!.toStringAsFixed(1)} minutes',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
      ],
    );
  }




  Widget _buildRoomList() {
    return Consumer<RoomProvider>(
      builder: (context, roomProvider, child) {
        if (roomProvider.roomDevices.isEmpty) {
          return const Center(
            child: Text('No rooms available'),
          );
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: roomProvider.roomDevices.length,
          itemBuilder: (context, index) {
            final roomName = roomProvider.roomDevices.keys.elementAt(index);
            final devices = roomProvider.roomDevices[roomName]!;
            final totalUsage = devices.fold<double>(
              0.0,
                  (sum, device) => sum + (device['power'] ?? 0),
            );
            int totalPowerAsInt = totalUsage.toInt();
            return _buildRoomItem(roomName, '$totalPowerAsInt W');
          },
        );
      },
    );
  }

  Widget _buildRoomItem(String room, String usage) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        title: Text(
          room,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          usage,
          style: TextStyle(
            color: Colors.grey.shade600,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EnergyMonitorScreen(roomName: room),
            ),
          );
        },
      ),
    );
  }
}
class ChartPainter extends StatelessWidget {
  final String filter;
  const ChartPainter({super.key, required this.filter});

  @override
  Widget build(BuildContext context) {
    final usageStats = Provider.of<DevicesProvider>(context)
        .getEnergyStats(filter);


    final maxUsage = usageStats.isEmpty
        ? 1.0
        : usageStats.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    final points = <Offset>[];
    final labelTexts = <String>[];

    for (int i = 0; i < usageStats.length; i++) {
      final x = i / (usageStats.length - 1) * 300; // width
      final y = 150 - (usageStats[i].value / maxUsage * 120); // height scaling
      points.add(Offset(x, y));
      labelTexts.add('${usageStats[i].key.day}/${usageStats[i].key.month}');
    }

    return CustomPaint(
      size: const Size(double.infinity, 150),
      painter: _UsageChartPainter(points: points, labels: labelTexts),
    );
  }
}

class _UsageChartPainter extends CustomPainter {
  final List<Offset> points;
  final List<String> labels;

  _UsageChartPainter({required this.points, required this.labels});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;


    final dotPaint = Paint()
      ..color = Colors.green
      ..strokeWidth = 6
      ..style = PaintingStyle.fill;

    final path = Path();

    if (points.isNotEmpty) {
      path.moveTo(points[0].dx, points[0].dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, paint);

      for (var point in points) {
        canvas.drawCircle(point, 4, dotPaint);
      }

      final textStyle = TextStyle(color: Colors.grey.shade600, fontSize: 10);
      final textPainter = TextPainter(
        textAlign: TextAlign.center,
        //textDirection: TextDirection.ltr,
      );








      for (int i = 0; i < points.length && i < labels.length; i++) {
        textPainter.text = TextSpan(text: labels[i], style: textStyle);
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(points[i].dx - textPainter.width / 2, 150 + 4),
        );
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate)=>true;
}
