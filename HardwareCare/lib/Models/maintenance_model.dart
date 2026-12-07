class MaintenanceHistory {
  final String id;
  final String deviceName;
  final String date;
  final List<String> completedTasks;
  final String imagePath;

  MaintenanceHistory({
    required this.id,
    required this.deviceName,
    required this.date,
    required this.completedTasks,
    required this.imagePath,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'deviceName': deviceName,
        'date': date,
        'completedTasks': completedTasks,
        'imagePath': imagePath,
      };

  factory MaintenanceHistory.fromJson(Map<String, dynamic> json) => MaintenanceHistory(
        id: json['id'],
        deviceName: json['deviceName'],
        date: json['date'],
        completedTasks: List<String>.from(json['completedTasks'] ?? []),
        imagePath: json['imagePath'] ?? '',
      );
}