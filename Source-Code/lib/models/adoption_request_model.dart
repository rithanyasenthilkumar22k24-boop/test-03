/// Status of a user's adoption application.
enum AdoptionStatus { pending, approved, rejected }

/// Represents an adoption request submitted by an adopter.
class AdoptionRequestModel {
  const AdoptionRequestModel({
    required this.id,
    required this.dogId,
    required this.dogName,
    required this.applicantName,
    required this.applicantEmail,
    required this.applicantPhone,
    required this.notes,
    required this.createdAt,
    this.status = AdoptionStatus.pending,
  });

  final String id;
  final String dogId;
  final String dogName;
  final String applicantName;
  final String applicantEmail;
  final String applicantPhone;
  final String notes;
  final DateTime createdAt;
  final AdoptionStatus status;

  AdoptionRequestModel copyWith({AdoptionStatus? status}) {
    return AdoptionRequestModel(
      id: id,
      dogId: dogId,
      dogName: dogName,
      applicantName: applicantName,
      applicantEmail: applicantEmail,
      applicantPhone: applicantPhone,
      notes: notes,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }
}
