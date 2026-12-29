import 'package:material_ui/material_ui.dart';

import '../models/adoption_request_model.dart';
import '../services/adoption_service.dart';

/// State holder for user adoption applications and admin review actions.
class AdoptionProvider extends ChangeNotifier {
  AdoptionProvider({AdoptionService? adoptionService})
      : _adoptionService = adoptionService ?? AdoptionService();

  final AdoptionService _adoptionService;

  List<AdoptionRequestModel> get requests => _adoptionService.fetchRequests();

  Future<void> loadRequests() async {
    await _adoptionService.loadRequests();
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
