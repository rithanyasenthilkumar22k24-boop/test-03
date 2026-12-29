import 'package:cloud_firestore/cloud_firestore.dart';

import '../firebase/firebase_config.dart';
import '../models/adoption_request_model.dart';

/// Exception thrown when a user attempts to submit a duplicate active request.
class DuplicateRequestException implements Exception {
  const DuplicateRequestException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Persists and manages adoption applications in Firebase Firestore with a
/// local in-memory fallback when Firebase is unconfigured.
class AdoptionService {
  final List<AdoptionRequestModel> _requests = [];
  int _sequence = 0;
  String _activeUserId = 'guest';

  /// Generates a unique, collision-free request ID.
  String generateRequestId() {
    _sequence += 1;
    final micros = DateTime.now().microsecondsSinceEpoch;
    return 'REQ-$micros-$_sequence';
  }

  List<AdoptionRequestModel> fetchRequests() => List.unmodifiable(_requests);

  List<AdoptionRequestModel> fetchRequestsForUser(String userId) {
    return List.unmodifiable(
      _requests.where((request) => request.userId == userId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    );
  }

  void setActiveUser(String? userId) {
    _activeUserId =
        userId != null && userId.isNotEmpty ? userId : 'guest';
  }

  String get activeUserId => _activeUserId;

  bool hasActiveRequestForDog(String dogId, {String? userId}) {
    return _requests.any(
      (r) =>
          r.dogId == dogId &&
          (userId == null || r.userId == userId) &&
          (r.status == AdoptionStatus.pending ||
              r.status == AdoptionStatus.approved),
    );
  }

  Future<List<AdoptionRequestModel>> loadRequests({String? userId}) async {
    final effectiveUserId =
        userId ?? _activeUserId;
    if (FirebaseConfig.isInitialized) {
      final collection = FirebaseFirestore.instance
          .collection(FirebaseConfig.adoptionRequestsCollection)
          .where('userId', isEqualTo: effectiveUserId);
      final snapshot = await collection.get();
      if (snapshot.docs.isNotEmpty) {
        _requests
          ..clear()
          ..addAll(
            snapshot.docs
                .map((doc) => AdoptionRequestModel.fromMap(doc.data(), doc.id)),
          );
      } else if (effectiveUserId != 'guest') {
        _requests.removeWhere((request) => request.userId == effectiveUserId);
      }
    }
    _activeUserId = effectiveUserId;
    return fetchRequestsForUser(effectiveUserId);
  }

  Future<void> submitRequest(AdoptionRequestModel request) async {
    if (hasActiveRequestForDog(request.dogId, userId: request.userId)) {
      throw DuplicateRequestException(
        'You already have an active adoption request for ${request.dogName}.',
      );
    }

    final assignedId =
        request.id.isEmpty ? generateRequestId() : request.id;
    final stored = AdoptionRequestModel(
      id: assignedId,
      dogId: request.dogId,
      dogName: request.dogName,
      applicantName: request.applicantName,
      applicantEmail: request.applicantEmail,
      applicantPhone: request.applicantPhone,
      applicantAddress: request.applicantAddress,
      livingEnvironment: request.livingEnvironment,
      previousPetExperience: request.previousPetExperience,
      reasonForAdoption: request.reasonForAdoption,
      userId: request.userId,
      notes: request.notes,
      createdAt: request.createdAt,
      status: request.status,
    );

    if (FirebaseConfig.isInitialized) {
      await FirebaseFirestore.instance
          .collection(FirebaseConfig.adoptionRequestsCollection)
          .doc(stored.id)
          .set({
        ...stored.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    _requests.insert(0, stored);
  }

  Future<List<AdoptionRequestModel>> loadAllRequests() async {
    if (FirebaseConfig.isInitialized) {
      final snapshot = await FirebaseFirestore.instance
          .collection(FirebaseConfig.adoptionRequestsCollection)
          .get();
      _requests
        ..clear()
        ..addAll(
          snapshot.docs
              .map((doc) => AdoptionRequestModel.fromMap(doc.data(), doc.id)),
        );
    }
    return List.unmodifiable(_requests);
  }

  Future<void> updateStatus(String requestId, AdoptionStatus status) async {
    if (FirebaseConfig.isInitialized) {
      await FirebaseFirestore.instance
          .collection(FirebaseConfig.adoptionRequestsCollection)
          .doc(requestId)
          .set({
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _requests[index] = _requests[index].copyWith(status: status);
    }
  }
}
