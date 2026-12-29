import 'package:cloud_firestore/cloud_firestore.dart';

import '../firebase/firebase_config.dart';
import '../models/adoption_request_model.dart';

/// Persists and manages adoption applications in Firebase Firestore with a
/// local in-memory fallback when Firebase is unconfigured.
class AdoptionService {
  final List<AdoptionRequestModel> _requests = [];

  List<AdoptionRequestModel> fetchRequests() => List.unmodifiable(_requests);

  Future<List<AdoptionRequestModel>> loadRequests() async {
    if (FirebaseConfig.isInitialized) {
      final snapshot = await FirebaseFirestore.instance
          .collection(FirebaseConfig.adoptionRequestsCollection)
          .get();
      if (snapshot.docs.isNotEmpty) {
        _requests
          ..clear()
          ..addAll(
            snapshot.docs
                .map((doc) => AdoptionRequestModel.fromMap(doc.data(), doc.id)),
          );
      }
    }
    return List.unmodifiable(_requests);
  }

  Future<void> submitRequest(AdoptionRequestModel request) async {
    if (FirebaseConfig.isInitialized) {
      await FirebaseFirestore.instance
          .collection(FirebaseConfig.adoptionRequestsCollection)
          .doc(request.id)
          .set(request.toMap());
    }
    _requests.insert(0, request);
  }

  Future<void> updateStatus(String requestId, AdoptionStatus status) async {
    if (FirebaseConfig.isInitialized) {
      await FirebaseFirestore.instance
          .collection(FirebaseConfig.adoptionRequestsCollection)
          .doc(requestId)
          .set({'status': status.name}, SetOptions(merge: true));
    }
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _requests[index] = _requests[index].copyWith(status: status);
    }
  }
}
