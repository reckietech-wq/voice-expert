class WorkstationModel {
  final int id;
  final String label;

  WorkstationModel({
    required this.id,
    required this.label,
  });

  factory WorkstationModel.fromJson(Map<String, dynamic> json) {
    return WorkstationModel(
      id: json['id'] ?? 0,
      label: json['station_name'] ?? json['name'] ?? json['label'] ?? json['workstationName'] ?? json['title'] ?? 'Unknown Workstation',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': label,
    };
  }
}
