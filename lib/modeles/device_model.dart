class Device {
  final int id;
  final String name;
  String status;
  final String roomName;
  final String deviceType;
  final double power;
  final double current;
  final double? usageDuration;
  final DateTime? timestamp;

  Device({
    required this.id,
    required this.name,
    required this.status,
    required this.roomName,
    required this.deviceType,
    required this.power,
    required this.current,
    this.usageDuration,
    this.timestamp,
  });

  factory Device.fromMap(
      Map<String, dynamic> data,
      String roomName,
      String deviceType,
      double? usage,
      DateTime? timestamp,
      ) {
    return Device(
        id: data['id'],
        name: data['name'],
        status: data['status'],
        roomName: roomName,
        deviceType: deviceType,
        power: (data['powerW'] ?? 0).toDouble(),
        current: (data['currentA'] ?? 0).toDouble(),
        usageDuration: usage,
        timestamp: timestamp,
        );
    }
}
