/// Status of a user's adoption application.
enum AdoptionStatus { pending, approved, rejected }

/// Represents a complete adoption application submitted by an adopter.
class AdoptionRequestModel {
  const AdoptionRequestModel({
    required this.id,
    required this.dogId,
    required this.dogName,
    required this.applicantName,
    required this.applicantEmail,
    required this.applicantPhone,
    this.applicantAddress = '',
    this.livingEnvironment = 'House with Yard',
    this.previousPetExperience = '',
    this.reasonForAdoption = '',
    this.userId = 'guest',
    this.notes = '',
    required this.createdAt,
    this.status = AdoptionStatus.pending,
  });

  final String id;
  final String dogId;
  final String dogName;
  final String applicantName;
  final String applicantEmail;
  final String applicantPhone;
  final String applicantAddress;
  final String livingEnvironment;
  final String previousPetExperience;
  final String reasonForAdoption;
  final String userId;
  final String notes;
  final DateTime createdAt;
  final AdoptionStatus status;

  AdoptionRequestModel copyWith({
    String? id,
    String? dogId,
    String? dogName,
    String? applicantName,
    String? applicantEmail,
    String? applicantPhone,
    String? applicantAddress,
    String? livingEnvironment,
    String? previousPetExperience,
    String? reasonForAdoption,
    String? userId,
    String? notes,
    DateTime? createdAt,
    AdoptionStatus? status,
  }) {
    return AdoptionRequestModel(
      id: id ?? this.id,
      dogId: dogId ?? this.dogId,
      dogName: dogName ?? this.dogName,
      applicantName: applicantName ?? this.applicantName,
      applicantEmail: applicantEmail ?? this.applicantEmail,
      applicantPhone: applicantPhone ?? this.applicantPhone,
      applicantAddress: applicantAddress ?? this.applicantAddress,
      livingEnvironment: livingEnvironment ?? this.livingEnvironment,
      previousPetExperience:
          previousPetExperience ?? this.previousPetExperience,
      reasonForAdoption: reasonForAdoption ?? this.reasonForAdoption,
      userId: userId ?? this.userId,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'dogId': dogId,
      'dogName': dogName,
      'applicantName': applicantName,
      'applicantEmail': applicantEmail,
      'applicantPhone': applicantPhone,
      'applicantAddress': applicantAddress,
      'livingEnvironment': livingEnvironment,
      'previousPetExperience': previousPetExperience,
      'reasonForAdoption': reasonForAdoption,
      'userId': userId,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'status': status.name,
    };
  }

  factory AdoptionRequestModel.fromMap(Map<String, dynamic> map, String id) {
    final statusName = (map['status'] as String?) ?? 'pending';
    final status = AdoptionStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => AdoptionStatus.pending,
    );
    return AdoptionRequestModel(
      id: id,
      dogId: (map['dogId'] as String?) ?? '',
      dogName: (map['dogName'] as String?) ?? '',
      applicantName: (map['applicantName'] as String?) ?? '',
      applicantEmail: (map['applicantEmail'] as String?) ?? '',
      applicantPhone: (map['applicantPhone'] as String?) ?? '',
      applicantAddress: (map['applicantAddress'] as String?) ?? '',
      livingEnvironment:
          (map['livingEnvironment'] as String?) ?? 'House with Yard',
      previousPetExperience:
          (map['previousPetExperience'] as String?) ?? '',
      reasonForAdoption: (map['reasonForAdoption'] as String?) ?? '',
      userId: (map['userId'] as String?) ?? 'guest',
      notes: (map['notes'] as String?) ?? '',
      createdAt: DateTime.tryParse((map['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      status: status,
    );
  }
}
