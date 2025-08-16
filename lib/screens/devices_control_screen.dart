import 'package:energy_monitoring_app/sub_screens/recommendations_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/device_provider.dart';
import '../modeles/device_model.dart';
import '../widgets/device_card.dart';

class DeviceScreen extends StatelessWidget {
  const DeviceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final deviceProvider = Provider.of<DevicesProvider>(context);
    final allDevices = deviceProvider.devices;

    final lightingDevices = allDevices
        .where((d) => d.deviceType.toLowerCase().contains('lighting'))
        .toList();
    final otherDevices = allDevices
        .where((d) => !d.deviceType.toLowerCase().contains('lighting'))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Home',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              // Navigate to settings screen
               Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => RecommendationsScreen()),
                          );
            },
          ),
        ],    
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.green.shade200,
        foregroundColor: Theme.of(context).colorScheme.onBackground,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer.withOpacity(0.1),
              Theme.of(context).colorScheme.background,
            ],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DeviceCategoryCard(
              title: 'Lighting',
              icon: Icons.lightbulb_outline,
              iconColor: Colors.amber.shade600,
              devices: lightingDevices,
              onAllToggle: (on) {
                deviceProvider.toggleCategoryDevices(lightingDevices, on);
              },
            ),
            const SizedBox(height: 20),
            DeviceCategoryCard(
              title: 'Other Devices',
              icon: Icons.devices_other,
              iconColor: Colors.blue.shade600,
              devices: otherDevices,
              onAllToggle: (on) {
                deviceProvider.toggleCategoryDevices(otherDevices, on);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class DeviceCategoryCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final List<Device> devices;
  final Function(bool) onAllToggle;

  const DeviceCategoryCard({
    super.key,
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.devices,
    required this.onAllToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                  ),
                ),
                const Spacer(),
                Text(
                  '${devices.length} devices',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.power_settings_new, size: 18),
                    label: const Text('Turn All On'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green,
                      side: BorderSide(color: Colors.green.shade100),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => onAllToggle(true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.power_off, size: 18),
                    label: const Text('Turn All Off'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: BorderSide(color: Colors.red.shade100),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => onAllToggle(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...devices.map((d) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DeviceCard(device: d),
                )),
          ],
        ),
      ),
    );
  }
}
