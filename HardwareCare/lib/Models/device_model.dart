class DeviceModel {
  final String id;
  final String name;
  final String brandModel;
  final DateTime lastMaintenanceDate;
  final DateTime nextMaintenanceDate;
  final int intervalMonths;

  DeviceModel({
    required this.id,
    required this.name,
    required this.brandModel,
    required this.lastMaintenanceDate,
    required this.nextMaintenanceDate,
    required this.intervalMonths,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'brandModel': brandModel,
        'lastMaintenanceDate': lastMaintenanceDate.toIso8601String(),
        'nextMaintenanceDate': nextMaintenanceDate.toIso8601String(),
        'intervalMonths': intervalMonths,
      };

  factory DeviceModel.fromJson(Map<String, dynamic> json) => DeviceModel(
        id: json['id'],
        name: json['name'],
        brandModel: json['brandModel'],
        lastMaintenanceDate: DateTime.parse(json['lastMaintenanceDate']),
        nextMaintenanceDate: DateTime.parse(json['nextMaintenanceDate']),
        intervalMonths: json['intervalMonths'],
      );
}