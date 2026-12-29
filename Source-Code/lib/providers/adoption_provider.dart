import 'package:material_ui/material_ui.dart';

import '../models/adoption_request_model.dart';
import '../services/adoption_service.dart';

/// State holder for user adoption requests and admin review actions.
class AdoptionProvider extends ChangeNotifier {
  AdoptionProvider({AdoptionService? adoptionService})
      : _adoptionService = adoptionService ?? AdoptionService();

  final AdoptionService _adoptionService;

  List<AdoptionRequestModel> get requests => _adoptionService.fetchRequests();

  void submitRequest(AdoptionRequestModel request) {
    _adoptionService.submitRequest(request);
    notifyListeners();
  }

  void updateStatus(String requestId, AdoptionStatus status) {
    _adoptionService.updateStatus(requestId, status);
    notifyListeners();
  }
}
