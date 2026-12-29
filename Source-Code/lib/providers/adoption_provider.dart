import 'package:material_ui/material_ui.dart';

import '../models/adoption_request_model.dart';
import '../services/adoption_service.dart';

/// State holder for user adoption applications, request history, status
/// filtering, and duplicate-request prevention.
class AdoptionProvider extends ChangeNotifier {
  AdoptionProvider({AdoptionService? adoptionService})
      : _adoptionService = adoptionService ?? AdoptionService();

  final AdoptionService _adoptionService;
  String _activeUserId = 'guest';

  List<AdoptionRequestModel> get requests =>
      _adoptionService.fetchRequestsForUser(_activeUserId);

  List<AdoptionRequestModel> get allRequests =>
      _adoptionService.fetchRequests();

  String generateRequestId() => _adoptionService.generateRequestId();

  bool hasActiveRequestForDog(String dogId, {String? userId}) =>
      _adoptionService.hasActiveRequestForDog(
        dogId,
        userId: userId ?? _activeUserId,
      );

  List<AdoptionRequestModel> filteredRequests({AdoptionStatus? status}) {
    if (status == null) return requests;
    return requests.where((r) => r.status == status).toList();
  }

  void setActiveUser(String? userId) {
    _activeUserId =
        userId != null && userId.isNotEmpty ? userId : 'guest';
    _adoptionService.setActiveUser(_activeUserId);
  }

  Future<void> loadRequests() async {
    await _adoptionService.loadRequests(userId: _activeUserId);
    notifyListeners();
  }

  Future<void> loadAllRequests() async {
    await _adoptionService.loadAllRequests();
    notifyListeners();
  }

  Future<void> submitRequest(AdoptionRequestModel request) async {
    await _adoptionService.submitRequest(request);
    notifyListeners();
  }

  Future<void> updateStatus(String requestId, AdoptionStatus status) async {
    await _adoptionService.updateStatus(requestId, status);
    notifyListeners();
  }
}
