class Room {
  final String name;
  final double totalPower;
  final List<Device> devices;

  Room({required this.name, required this.totalPower, required this.devices});
}

class Device {
  final String name;
  final double power;

  Device({required this.name, required this.power});
}
