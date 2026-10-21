/// Model Profil Pengguna & Usaha Kuliner SIGAS
class UserProfile {
  final String uid;
  final String fullName;
  final String phoneNumber;
  final String email;
  final String businessName;
  final String businessCategory;
  final String locationAddress;
  final String lpgType;
  final int lpgCount;
  final String emergencyPhone;
  final DateTime updatedAt;

  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    this.businessName = 'Kios Kuliner',
    this.businessCategory = 'Warung Nasi / Warteg',
    this.locationAddress = 'Pusat Kuliner UMKM',
    this.lpgType = 'LPG 3 kg (Melon)',
    this.lpgCount = 2,
    this.emergencyPhone = '',
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'full_name': fullName,
      'phone_number': phoneNumber,
      'email': email,
      'business_name': businessName,
      'business_category': businessCategory,
      'location_address': locationAddress,
      'lpg_type': lpgType,
      'lpg_count': lpgCount,
      'emergency_phone': emergencyPhone,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory UserProfile.fromMap(String uid, Map<dynamic, dynamic> map) {
    return UserProfile(
      uid: uid,
      fullName: map['full_name']?.toString() ?? 'Pengelola Kios',
      phoneNumber: map['phone_number']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      businessName: map['business_name']?.toString() ?? 'Warung Makan Kuliner',
      businessCategory: map['business_category']?.toString() ?? 'Warung Nasi / Warteg',
      locationAddress: map['location_address']?.toString() ?? 'Pusat Kuliner Sentra UMKM',
      lpgType: map['lpg_type']?.toString() ?? 'LPG 3 kg (Melon)',
      lpgCount: (map['lpg_count'] as num?)?.toInt() ?? 2,
      emergencyPhone: map['emergency_phone']?.toString() ?? '',
      updatedAt: map['updated_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch((map['updated_at'] as num).toInt())
          : DateTime.now(),
    );
  }

  UserProfile copyWith({
    String? fullName,
    String? phoneNumber,
    String? email,
    String? businessName,
    String? businessCategory,
    String? locationAddress,
    String? lpgType,
    int? lpgCount,
    String? emergencyPhone,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      businessName: businessName ?? this.businessName,
      businessCategory: businessCategory ?? this.businessCategory,
      locationAddress: locationAddress ?? this.locationAddress,
      lpgType: lpgType ?? this.lpgType,
      lpgCount: lpgCount ?? this.lpgCount,
      emergencyPhone: emergencyPhone ?? this.emergencyPhone,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
