import '../models/adoption_request_model.dart';

/// Manages submission and status updates for adoption applications.
class AdoptionService {
  final List<AdoptionRequestModel> _requests = [];

  List<AdoptionRequestModel> fetchRequests() => List.unmodifiable(_requests);

  void submitRequest(AdoptionRequestModel request) {
    _requests.insert(0, request);
  }

  void updateStatus(String requestId, AdoptionStatus status) {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _requests[index] = _requests[index].copyWith(status: status);
    }
  }
}
