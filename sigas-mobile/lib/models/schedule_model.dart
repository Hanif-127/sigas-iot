/// Model Pengaturan Jadwal Buka & Tutup Dapur UMKM
class ScheduleModel {
  final String id;
  final String name;
  final String openTime;  // e.g. "06:00"
  final String closeTime; // e.g. "21:00"
  final List<String> activeDays; // e.g. ["S", "S", "R", "K", "J"]
  final bool isActive;

  const ScheduleModel({
    required this.id,
    required this.name,
    required this.openTime,
    required this.closeTime,
    required this.activeDays,
    this.isActive = true,
  });

  ScheduleModel copyWith({
    String? id,
    String? name,
    String? openTime,
    String? closeTime,
    List<String>? activeDays,
    bool? isActive,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      name: name ?? this.name,
      openTime: openTime ?? this.openTime,
      closeTime: closeTime ?? this.closeTime,
      activeDays: activeDays ?? this.activeDays,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'open_time': openTime,
      'close_time': closeTime,
      'active_days': activeDays,
      'is_active': isActive,
    };
  }

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id'] as String? ?? '1',
      name: json['name'] as String? ?? 'Jadwal Reguler',
      openTime: json['open_time'] as String? ?? '06:00',
      closeTime: json['close_time'] as String? ?? '21:00',
      activeDays: (json['active_days'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['S', 'S', 'R', 'K', 'J'],
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}
