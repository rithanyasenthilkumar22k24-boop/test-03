import 'package:material_ui/material_ui.dart';

import '../models/adoption_request_model.dart';
import '../providers/notification_provider.dart';
import '../services/adoption_service.dart';

/// State holder for user adoption applications, request history, status
/// filtering, and duplicate-request prevention.
class AdoptionProvider extends ChangeNotifier {
  final AdoptionService _adoptionService;
  NotificationProvider? notificationProvider;
  String _activeUserId = 'guest';

  AdoptionProvider({
    AdoptionService? adoptionService,
    this.notificationProvider,
  }) : _adoptionService = adoptionService ?? AdoptionService();

  void attachNotificationProvider(NotificationProvider provider) {
    notificationProvider = provider;
  }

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
    final stored = _adoptionService.fetchRequests().firstOrNull ?? request;
    await notificationProvider?.notifyRequestSubmitted(stored);
    notifyListeners();
  }

  Future<void> updateStatus(String requestId, AdoptionStatus status) async {
    await _adoptionService.updateStatus(requestId, status);
    final updated = _adoptionService
        .fetchRequests()
        .where((r) => r.id == requestId)
        .firstOrNull;
    if (updated != null) {
      await notificationProvider?.notifyStatusChanged(updated);
    }
    notifyListeners();
  }
}
